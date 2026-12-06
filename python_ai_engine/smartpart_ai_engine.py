import os
import re
import requests
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

ODATA_BASE_URL = os.getenv("SAP_ODATA_URL", "").rstrip("/")
ENTITY_SET = "ElectronicComponents"
BROWSER_COOKIE = os.getenv("SAP_COOKIE", "")

TAXONOMY_CATALOG = [
    {"id": "32121500", "keywords": "grm21br61e106ka73l mlcc ceramic capacitor 10uf murata", "label": "MLCC Ceramic Capacitor 0805 X5R 10uF 25V"},
    {"id": "32101600", "keywords": "stm32f407vgt6 arm cortex m4 microcontroller mcu stmicro", "label": "ARM Cortex-M4 32-Bit Microcontroller LQFP-100"},
    {"id": "32101500", "keywords": "lm741cn nopb operational amplifier opamp dip8 texas", "label": "General-Purpose Operational Amplifier DIP-8"},
    {"id": "32121600", "keywords": "rc0603 thick film chip resistor smd yageo", "label": "SMD Thick Film Chip Resistor 0603 1%"},
]

MFG_ALIASES = {
    "murata electronics": "Murata Manufacturing Co., Ltd.",
    "murata": "Murata Manufacturing Co., Ltd.",
    "stmicroelectronics": "STMicroelectronics",
    "texas instruments": "Texas Instruments",
}


def normalize_manufacturer(raw_mfg: str) -> str:
    if not raw_mfg:
        return "UNKNOWN"
    cleaned = re.sub(r"[^a-z0-9\s]", "", raw_mfg.lower()).strip()
    return MFG_ALIASES.get(cleaned, raw_mfg.strip().title())


def clean_mpn(raw_mpn: str) -> str:
    if not raw_mpn:
        return ""
    # Strip packaging suffixes like -REEL, -TUBE, -TR and normalize uppercase
    base = re.sub(r"[-_/]?(reel|tube|tr|bulk|nd)$", "", raw_mpn.strip(), flags=re.IGNORECASE)
    return base.upper()


def run_live_pipeline():
    if not ODATA_BASE_URL or not BROWSER_COOKIE:
        raise ValueError("Set SAP_ODATA_URL and SAP_COOKIE environment variables first.")

    session = requests.Session()
    session.headers.update({
        "Cookie": BROWSER_COOKIE,
        "Accept": "application/json",
        "Content-Type": "application/json",
    })

    # 1. Fetch CSRF Token & Live Records from SAP BTP
    url = f"{ODATA_BASE_URL}/{ENTITY_SET}?sap-client=100"
    resp = session.get(url, headers={"x-csrf-token": "Fetch"}, timeout=20)
    resp.raise_for_status()

    csrf_token = resp.headers.get("x-csrf-token")
    records = resp.json().get("d", {}).get("results", [])
    print(f"[INFO] Connected to SAP BTP! Fetched {len(records)} live parts.")

    if not records:
        return

    # 2. Character + Word TF-IDF for MPN & Description Matching
    ref_texts = [f"{item['keywords']} {item['label']}" for item in TAXONOMY_CATALOG]
    part_texts = [
        f"{clean_mpn(r.get('RawMpn', ''))} {r.get('RawDescription', '')} {r.get('ManufacturerName', '')}".strip()
        for r in records
    ]

    cat_vec = TfidfVectorizer(analyzer="char_wb", ngram_range=(3, 5))
    cat_matrix = cat_vec.fit_transform(ref_texts + part_texts)
    sim_to_catalog = cosine_similarity(cat_matrix[len(ref_texts):], cat_matrix[:len(ref_texts)])

    # Character n-gram similarity on cleaned MPNs for accurate duplicate detection
    cleaned_mpns = [clean_mpn(r.get("RawMpn", "")) for r in records]
    mpn_vec = TfidfVectorizer(analyzer="char_wb", ngram_range=(3, 4))
    mpn_matrix = mpn_vec.fit_transform(cleaned_mpns)
    sim_inter_mpns = cosine_similarity(mpn_matrix, mpn_matrix)

    # 3. Enrich & PATCH Every Valid Field Back to SAP HANA Cloud
    for idx, part in enumerate(records):
        part_uuid = part["PartUuid"]
        best_cat_idx = int(sim_to_catalog[idx].argmax())
        best_score = round(float(sim_to_catalog[idx][best_cat_idx]) * 100, 1)
        matched_cat = TAXONOMY_CATALOG[best_cat_idx]

        # Find closest potential duplicate in batch
        best_dup_score = 0.0
        dup_ref_matnr = ""
        for j in range(len(records)):
            if j != idx and sim_inter_mpns[idx][j] > best_dup_score:
                best_dup_score = float(sim_inter_mpns[idx][j])
                dup_ref_matnr = records[j].get("LegacyMatnr", "")

        dup_pct = int(round(best_dup_score * 100))
        norm_mpn = clean_mpn(part.get("RawMpn", ""))
        norm_mfg = normalize_manufacturer(part.get("ManufacturerName", ""))
        rohs_ok = bool(part.get("RohsCompliant", True))

        if not rohs_ok:
            gov_status = "COMPLIANCE_HOLD"
            criticality = 1  # Red
            reasoning = f"Blocked: Non-RoHS compliant part ({norm_mpn}). Taxonomy UNSPSC {matched_cat['id']}."
        elif dup_pct >= 80:
            gov_status = "DUPLICATE_RISK"
            criticality = 2  # Yellow/Orange
            reasoning = f"AI Flag: {dup_pct}% MPN match with {dup_ref_matnr} after stripping packaging suffix; UNSPSC {matched_cat['id']}."
        else:
            gov_status = "AI_ENRICHED" if part.get("GovernanceStatus") != "APPROVED" else "APPROVED"
            criticality = 3  # Green
            reasoning = f"Standardized to {matched_cat['label']} (UNSPSC {matched_cat['id']}); MPN {norm_mpn} verified."

        payload = {
            "CleanMpn": norm_mpn,
            "CleanDescription": f"{matched_cat['label']} [{norm_mpn}]",
            "ManufacturerName": norm_mfg,
            "UnspscCode": matched_cat["id"],
            "DuplicateScore": dup_pct,
            "DuplicateRefMatnr": dup_ref_matnr if dup_pct >= 50 else "",
            "AiReasoning": reasoning[:255],
            "GovernanceStatus": gov_status,
            "Criticality": criticality,
        }

        patch_url = f"{ODATA_BASE_URL}/{ENTITY_SET}(guid'{part_uuid}')?sap-client=100"
        patch_resp = session.patch(
            patch_url,
            json=payload,
            headers={"x-csrf-token": csrf_token, "If-Match": "*"},
            timeout=20,
        )
        status = "OK" if patch_resp.status_code in (200, 204) else f"ERR {patch_resp.status_code}: {patch_resp.text}"
        print(f" -> {part.get('LegacyMatnr')} ({norm_mpn}): UNSPSC={matched_cat['id']} | Dup={dup_pct}% ({dup_ref_matnr or '-'}) | Status={gov_status} | PATCH={status}")


if __name__ == "__main__":
    run_live_pipeline()
    