@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'SmartPart Interface View'
define root view entity ZI_SP_PART_KVK
  as select from zsp_part_stg_kvk
{
  key part_uuid             as PartUuid,
      legacy_matnr          as LegacyMatnr,
      raw_mpn               as RawMpn,
      raw_description       as RawDescription,
      manufacturer_name     as ManufacturerName,
      clean_mpn             as CleanMpn,
      clean_description     as CleanDescription,
      unspsc_code           as UnspscCode,
      base_uom              as BaseUom,
      plant                 as Plant,
      rohs_compliant        as RohsCompliant,
      duplicate_score       as DuplicateScore,
      duplicate_ref_matnr   as DuplicateRefMatnr,
      governance_status     as GovernanceStatus,
      ai_reasoning          as AiReasoning,
      criticality           as Criticality,
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.lastChangedBy: true
      last_changed_by       as LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt
}
