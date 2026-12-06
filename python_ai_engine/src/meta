@Metadata.layer: #CORE
@UI: {
  headerInfo: {
    typeName: 'Electronic Component',
    typeNamePlural: 'Electronic Components',
    title: { type: #STANDARD, value: 'RawMpn' },
    description: { type: #STANDARD, value: 'ManufacturerName' }
  }
}
annotate entity ZC_SP_PART_KVK with
{
  @UI.facet: [
    { id: 'GeneralData', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'Legacy R/3 & Component Details', position: 10 },
    { id: 'AIGovernance', purpose: #STANDARD, type: #FIELDGROUP_REFERENCE, targetQualifier: 'AIGroup', label: 'AI Cleansing & Duplicate Analysis', position: 20 }
  ]

  @UI.hidden: true
  PartUuid;

  @UI: { lineItem: [ { position: 10, importance: #HIGH } ],
         selectionField: [ { position: 10 } ],
         identification: [ { position: 10 } ] }
  @EndUserText.label: 'Legacy R/3 Matnr'
  LegacyMatnr;

  @UI: { lineItem: [ { position: 20, importance: #HIGH },
                     { type: #FOR_ACTION, dataAction: 'runAiHarmonize', label: 'Run AI Harmonization' },
                     { type: #FOR_ACTION, dataAction: 'approvePart', label: 'Approve for S/4HANA' } ],
         selectionField: [ { position: 20 } ],
         identification: [ { position: 20 } ] }
  @EndUserText.label: 'Raw MPN'
  RawMpn;

  @UI: { lineItem: [ { position: 30, importance: #HIGH } ],
         identification: [ { position: 30 } ] }
  @EndUserText.label: 'Manufacturer'
  ManufacturerName;

  @UI: { lineItem: [ { position: 40, importance: #MEDIUM } ],
         identification: [ { position: 40 } ] }
  @EndUserText.label: 'Raw R/3 Description'
  RawDescription;

  @UI: { lineItem: [ { position: 50, importance: #HIGH, criticality: 'Criticality' } ],
         selectionField: [ { position: 30 } ],
         identification: [ { position: 50, criticality: 'Criticality' } ] }
  @EndUserText.label: 'Governance Status'
  GovernanceStatus;

  @UI: { lineItem: [ { position: 60, importance: #HIGH, criticality: 'Criticality' } ],
         fieldGroup: [ { qualifier: 'AIGroup', position: 10 } ] }
  @EndUserText.label: 'Duplicate Risk (%)'
  DuplicateScore;

  @UI: { fieldGroup: [ { qualifier: 'AIGroup', position: 20 } ] }
  @EndUserText.label: 'Standardized MPN'
  CleanMpn;

  @UI: { fieldGroup: [ { qualifier: 'AIGroup', position: 30 } ] }
  @EndUserText.label: 'Standardized Description'
  CleanDescription;

  @UI: { fieldGroup: [ { qualifier: 'AIGroup', position: 40 } ] }
  @EndUserText.label: 'UNSPSC Code'
  UnspscCode;

  @UI: { fieldGroup: [ { qualifier: 'AIGroup', position: 50 } ] }
  @EndUserText.label: 'Duplicate Reference'
  DuplicateRefMatnr;

  @UI: { fieldGroup: [ { qualifier: 'AIGroup', position: 60 } ] }
  @EndUserText.label: 'AI Steward Reasoning'
  AiReasoning;

  @UI: { identification: [ { position: 60 } ] }
  @EndUserText.label: 'Base UoM'
  BaseUom;

  @UI: { identification: [ { position: 70 } ] }
  @EndUserText.label: 'Plant'
  Plant;

  @UI: { identification: [ { position: 80 } ] }
  @EndUserText.label: 'RoHS Compliant'
  RohsCompliant;

  @UI.hidden: true
  Criticality;
}