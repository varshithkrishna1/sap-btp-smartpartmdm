global:

CLASS zbp_i_sp_part_kvk DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF zi_sp_part_kvk.
ENDCLASS.

CLASS zbp_i_sp_part_kvk IMPLEMENTATION.
ENDCLASS.

local:

CLASS lhc_Part DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Part RESULT result.

    METHODS runAiHarmonize FOR MODIFY
      IMPORTING keys FOR ACTION Part~runAiHarmonize RESULT result.

    METHODS approvePart FOR MODIFY
      IMPORTING keys FOR ACTION Part~approvePart RESULT result.

    METHODS setInitialDefaults FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Part~setInitialDefaults.

    METHODS validateMandatoryFields FOR VALIDATE ON SAVE
      IMPORTING keys FOR Part~validateMandatoryFields.

ENDCLASS.

CLASS lhc_Part IMPLEMENTATION.

  METHOD get_instance_authorizations.
    result = VALUE #( FOR key IN keys
      ( %tky = key-%tky
        %update = if_abap_behv=>auth-allowed
        %delete = if_abap_behv=>auth-allowed
        %action-runAiHarmonize = if_abap_behv=>auth-allowed
        %action-approvePart    = if_abap_behv=>auth-allowed ) ).
  ENDMETHOD.

  METHOD setInitialDefaults.
    READ ENTITIES OF zi_sp_part_kvk IN LOCAL MODE
      ENTITY Part
        FIELDS ( GovernanceStatus ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_parts).

    DELETE lt_parts WHERE GovernanceStatus IS NOT INITIAL.
    CHECK lt_parts IS NOT INITIAL.

    MODIFY ENTITIES OF zi_sp_part_kvk IN LOCAL MODE
      ENTITY Part
        UPDATE FIELDS ( GovernanceStatus Criticality DuplicateScore )
        WITH VALUE #( FOR ls_part IN lt_parts
          ( %tky             = ls_part-%tky
            GovernanceStatus = 'NEW'
            Criticality      = 2
            DuplicateScore   = 0 ) ).
  ENDMETHOD.

  METHOD validateMandatoryFields.
    READ ENTITIES OF zi_sp_part_kvk IN LOCAL MODE
      ENTITY Part
        FIELDS ( RawMpn ManufacturerName ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_parts).

    LOOP AT lt_parts INTO DATA(ls_part).
      IF ls_part-RawMpn IS INITIAL.
        APPEND VALUE #( %tky = ls_part-%tky ) TO failed-part.
        APPEND VALUE #( %tky        = ls_part-%tky
                        %state_area = 'VALIDATE_MPN'
                        %msg        = new_message_with_text(
                                        severity = if_abap_behv_message=>severity-error
                                        text     = 'Raw Manufacturer Part Number (MPN) is mandatory.' )
                        %element-RawMpn = if_abap_behv=>mk-on ) TO reported-part.
      ENDIF.

      IF ls_part-ManufacturerName IS INITIAL.
        APPEND VALUE #( %tky = ls_part-%tky ) TO failed-part.
        APPEND VALUE #( %tky        = ls_part-%tky
                        %state_area = 'VALIDATE_MFR'
                        %msg        = new_message_with_text(
                                        severity = if_abap_behv_message=>severity-error
                                        text     = 'Manufacturer Name is mandatory for Master Data Governance.' )
                        %element-ManufacturerName = if_abap_behv=>mk-on ) TO reported-part.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

 METHOD runAiHarmonize.
    DATA lt_updates TYPE TABLE FOR UPDATE zi_sp_part_kvk.

    READ ENTITIES OF zi_sp_part_kvk IN LOCAL MODE
      ENTITY Part
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_parts).

    SELECT part_uuid, legacy_matnr, raw_mpn, clean_mpn
      FROM zsp_part_stg_kvk
      INTO TABLE @DATA(lt_existing).

    LOOP AT lt_parts INTO DATA(ls_part).
      DATA(lv_mpn_str) = CONV string( to_upper( condense( val = ls_part-RawMpn ) ) ).
      REPLACE ALL OCCURRENCES OF '-REEL' IN lv_mpn_str WITH ''.
      REPLACE ALL OCCURRENCES OF '/NOPB' IN lv_mpn_str WITH ''.
      REPLACE ALL OCCURRENCES OF '-'     IN lv_mpn_str WITH ''.
      lv_mpn_str = condense( val = lv_mpn_str del = ` ` ).

      DATA lv_clean_mpn TYPE c LENGTH 40.
      lv_clean_mpn = lv_mpn_str.

      DATA(lv_upper_desc) = to_upper( ls_part-RawDescription ).
      DATA lv_unspsc      TYPE c LENGTH 10 VALUE '32101500'.
      DATA(lv_clean_desc) = to_upper( condense( ls_part-RawDescription ) ).

      IF lv_upper_desc CS 'CAP' OR lv_upper_desc CS 'CAPACITOR'.
        lv_unspsc     = '32121500'.
        lv_clean_desc = |CAPACITOR, CERAMIC \| MPN: { lv_clean_mpn } \| MFR: { to_upper( ls_part-ManufacturerName ) }|.
      ELSEIF lv_upper_desc CS 'MCU' OR lv_upper_desc CS 'IC ' OR lv_upper_desc CS 'OPAMP'.
        lv_unspsc     = '32101600'.
        lv_clean_desc = |INTEGRATED CIRCUIT \| MPN: { lv_clean_mpn } \| MFR: { to_upper( ls_part-ManufacturerName ) }|.
      ENDIF.

      DATA(lv_dup_score) = 5.
      DATA lv_dup_ref    TYPE c LENGTH 18.
      DATA lv_status     TYPE c LENGTH 15 VALUE 'HARMONIZED'.
      DATA(lv_crit)      = 3.
      DATA lv_reason     TYPE c LENGTH 255 VALUE 'MPN normalized, UNSPSC assigned, RoHS verified. Ready for S/4HANA.'.

      LOOP AT lt_existing INTO DATA(ls_ex) WHERE part_uuid <> ls_part-PartUuid.
        DATA(lv_ex_str) = CONV string( to_upper( condense( val = ls_ex-raw_mpn ) ) ).
        REPLACE ALL OCCURRENCES OF '-REEL' IN lv_ex_str WITH ''.
        REPLACE ALL OCCURRENCES OF '/NOPB' IN lv_ex_str WITH ''.
        REPLACE ALL OCCURRENCES OF '-'     IN lv_ex_str WITH ''.
        lv_ex_str = condense( val = lv_ex_str del = ` ` ).

        IF lv_ex_str = lv_mpn_str.
          lv_dup_score = 96.
          lv_dup_ref   = ls_ex-legacy_matnr.
          lv_status    = 'DUPLICATE_RISK'.
          lv_crit      = 1.
          lv_reason    = |High Duplicate Match (96%) with { ls_ex-legacy_matnr } after stripping packaging suffix.|.
          EXIT.
        ENDIF.
      ENDLOOP.

      IF ls_part-RohsCompliant = abap_false AND lv_dup_score < 80.
        lv_status = 'COMPLIANCE_HOLD'.
        lv_crit   = 1.
        lv_reason = 'Blocked: Component is non-RoHS compliant. Engineering waiver required.'.
      ENDIF.

      APPEND VALUE #( %tky              = ls_part-%tky
                      CleanMpn          = lv_clean_mpn
                      CleanDescription  = lv_clean_desc
                      UnspscCode        = lv_unspsc
                      DuplicateScore    = lv_dup_score
                      DuplicateRefMatnr = lv_dup_ref
                      GovernanceStatus  = lv_status
                      Criticality       = lv_crit
                      AiReasoning       = lv_reason ) TO lt_updates.
    ENDLOOP.

    MODIFY ENTITIES OF zi_sp_part_kvk IN LOCAL MODE
      ENTITY Part
        UPDATE FIELDS ( CleanMpn CleanDescription UnspscCode DuplicateScore
                        DuplicateRefMatnr GovernanceStatus Criticality AiReasoning )
        WITH lt_updates.

    READ ENTITIES OF zi_sp_part_kvk IN LOCAL MODE
      ENTITY Part
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_updated_parts).

    result = VALUE #( FOR ls_upd IN lt_updated_parts
      ( %tky   = ls_upd-%tky
        %param = ls_upd ) ).
  ENDMETHOD.

  METHOD approvePart.
    READ ENTITIES OF zi_sp_part_kvk IN LOCAL MODE
      ENTITY Part
        FIELDS ( RohsCompliant GovernanceStatus ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_check).

    DATA lt_valid_keys TYPE TABLE FOR ACTION IMPORT zi_sp_part_kvk~approvePart.

    LOOP AT lt_check INTO DATA(ls_chk).
      IF ls_chk-RohsCompliant = abap_false.
        APPEND VALUE #( %tky = ls_chk-%tky ) TO failed-part.
        APPEND VALUE #( %tky = ls_chk-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = 'Approval blocked: Component is non-RoHS compliant.' ) ) TO reported-part.
      ELSE.
        APPEND VALUE #( %tky = ls_chk-%tky ) TO lt_valid_keys.
      ENDIF.
    ENDLOOP.

    IF lt_valid_keys IS NOT INITIAL.
      MODIFY ENTITIES OF zi_sp_part_kvk IN LOCAL MODE
        ENTITY Part
          UPDATE FIELDS ( GovernanceStatus Criticality AiReasoning )
          WITH VALUE #( FOR key IN lt_valid_keys
            ( %tky             = key-%tky
              GovernanceStatus = 'APPROVED'
              Criticality      = 3
              AiReasoning      = 'Approved by Data Steward. Ready for S/4HANA API_PRODUCT_SRV syndication.' ) ).
    ENDIF.

    READ ENTITIES OF zi_sp_part_kvk IN LOCAL MODE
      ENTITY Part
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_parts).

    result = VALUE #( FOR ls_part IN lt_parts
      ( %tky   = ls_part-%tky
        %param = ls_part ) ).
  ENDMETHOD.

ENDCLASS.