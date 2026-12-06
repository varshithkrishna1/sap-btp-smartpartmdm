@EndUserText.label : 'SmartPart Material Master Staging Table'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zsp_part_stg_kvk {

  key client            : abap.clnt not null;
  key part_uuid         : sysuuid_x16 not null;
  legacy_matnr          : abap.char(18);
  raw_mpn               : abap.char(40);
  raw_description       : abap.char(100);
  manufacturer_name     : abap.char(40);
  clean_mpn             : abap.char(40);
  clean_description     : abap.char(100);
  unspsc_code           : abap.char(10);
  base_uom              : abap.unit(3);
  plant                 : abap.char(4);
  rohs_compliant        : abap_boolean;
  duplicate_score       : abap.int1;
  duplicate_ref_matnr   : abap.char(18);
  governance_status     : abap.char(15);
  ai_reasoning          : abap.char(255);
  criticality           : abap.int1;
  created_by            : abp_creation_user;
  created_at            : abp_creation_tstmpl;
  last_changed_by       : abp_locinst_lastchange_user;
  last_changed_at       : abp_locinst_lastchange_tstmpl;
  local_last_changed_at : abp_locinst_lastchange_tstmpl;

}