# SmartPart MDM — AI-Driven Master Data Governance & S/4HANA Readiness Hub

## Overview

SmartPart MDM is an AI-assisted Master Data Governance solution built on SAP BTP ABAP Cloud using RAP, SAP HANA Cloud, SAP Fiori Elements, and Python ML services.

The solution addresses enterprise master data quality challenges during SAP S/4HANA migration by identifying duplicate materials, standardizing supplier information, validating compliance requirements, and generating governed Golden Records.

<img width="1915" height="938" alt="Screenshot 2026-12-07 165114" src="https://github.com/user-attachments/assets/a1349825-3f87-4eb5-bce5-968e5b92d411" />
<img width="1917" height="937" alt="Screenshot 2026-12-07 165131" src="https://github.com/user-attachments/assets/cf525fc4-e421-4ae8-b1e4-2fe3b812f781" />


Architecture:

Legacy SAP R/3 / ECC Data
            |
            ↓
SAP BTP RAP Application
            |
            ↓
SAP HANA Cloud Staging Layer
            |
            ↓
Python AI Service
            |
            ↓
TF-IDF Similarity Engine
            |
            ↓
Golden Record Approval
            |
            ↓
S/4HANA Ready Master Data



sap-btp-smartpart-mdm

│
├── README.md
│
├── docs
│   ├── architecture.png
│   ├── fiori-dashboard.png
│   └── workflow.png
│
├── rap-backend
│   ├── data-model
│   ├── behavior-definition
│   ├── behavior-implementation
│   └── service-definition
│
├── fiori-app
│   ├── annotations
│   └── ui
│
├── ai-service
│   ├── app.py
│   ├── requirements.txt
│   └── model
│
└── sample-data
    └── material_master.csv


    
