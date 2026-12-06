CLASS zcl_sp_data_gen_kvk DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .
ENDCLASS.

CLASS zcl_sp_data_gen_kvk IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    DATA lt_parts TYPE STANDARD TABLE OF zsp_part_stg_kvk.
    DATA lv_ts    TYPE abp_creation_tstmpl.

    GET TIME STAMP FIELD lv_ts.
    DELETE FROM zsp_part_stg_kvk.

    lt_parts = VALUE #(
      ( part_uuid = cl_system_uuid=>create_uuid_x16_static( )
        legacy_matnr = 'R3-1000451'
        raw_mpn = 'GRM21BR61E106KA73L'
        raw_description = 'CAP CER 10UF 25V X5R 0805 MURATA'
        manufacturer_name = 'Murata Electronics'
        base_uom = 'EA'
        plant = '1000'
        rohs_compliant = abap_true
        governance_status = 'NEW'
        criticality = 2
        created_by = sy-uname
        created_at = lv_ts
        local_last_changed_at = lv_ts )

      ( part_uuid = cl_system_uuid=>create_uuid_x16_static( )
        legacy_matnr = 'R3-1000892'
        raw_mpn = 'grm21br61e106ka73l-reel'
        raw_description = '10uF 25V Ceramic Capacitor 0805'
        manufacturer_name = 'MURATA'
        base_uom = 'PC'
        plant = '1000'
        rohs_compliant = abap_true
        governance_status = 'NEW'
        criticality = 2
        created_by = sy-uname
        created_at = lv_ts
        local_last_changed_at = lv_ts )

      ( part_uuid = cl_system_uuid=>create_uuid_x16_static( )
        legacy_matnr = 'R3-2004110'
        raw_mpn = 'STM32F407VGT6'
        raw_description = 'IC MCU 32BIT 1MB FLASH 100LQFP'
        manufacturer_name = 'STMicroelectronics'
        base_uom = 'EA'
        plant = '2000'
        rohs_compliant = abap_true
        governance_status = 'NEW'
        criticality = 2
        created_by = sy-uname
        created_at = lv_ts
        local_last_changed_at = lv_ts )

      ( part_uuid = cl_system_uuid=>create_uuid_x16_static( )
        legacy_matnr = 'R3-9900123'
        raw_mpn = 'LM741CN/NOPB'
        raw_description = 'OPAMP GP 1 CIRCUIT 8DIP LEGACY'
        manufacturer_name = 'Texas Instruments'
        base_uom = 'EA'
        plant = '1000'
        rohs_compliant = abap_false
        governance_status = 'NEW'
        criticality = 2
        created_by = sy-uname
        created_at = lv_ts
        local_last_changed_at = lv_ts )
    ).

    INSERT zsp_part_stg_kvk FROM TABLE @lt_parts.
    out->write( |Successfully inserted { sy-dbcnt } legacy R/3 electronic component records.| ).
  ENDMETHOD.

ENDCLASS.