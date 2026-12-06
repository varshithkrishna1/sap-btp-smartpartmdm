@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'SmartPart Consumption View'
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZC_SP_PART_KVK
  provider contract transactional_query
  as projection on ZI_SP_PART_KVK
{
  key PartUuid,
      @Search.defaultSearchElement: true
      LegacyMatnr,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      RawMpn,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      RawDescription,
      ManufacturerName,
      CleanMpn,
      CleanDescription,
      UnspscCode,
      BaseUom,
      Plant,
      RohsCompliant,
      DuplicateScore,
      DuplicateRefMatnr,
      GovernanceStatus,
      AiReasoning,
      Criticality,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt
}
