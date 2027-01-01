CLASS zcl_cs02_customer_import DEFINITION PUBLIC FINAL CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    INTERFACES if_apj_dt_exec_object.
    INTERFACES if_apj_rt_exec_object.

    CONSTANTS:
      BEGIN OF gc_source,
        import TYPE zcst2_source VALUE 'I',
        manual TYPE zcst2_source VALUE 'M',
      END OF gc_source.

    TYPES:
      BEGIN OF gty_s_result,
        lines_read        TYPE i,
        valid             TYPE i,
        errors            TYPE i,
        customers         TYPE i,
        new_customers     TYPE i,
        addresses         TYPE i,
        new_addresses     TYPE i,
        contacts          TYPE i,
        new_contacts      TYPE i,
        staged_errors     TYPE i,
        duplicates        TYPE i,
        error_ids         TYPE zif_cs02_import_badi=>gty_t_ids,
        deleted_contacts  TYPE i,
        deleted_addresses TYPE i,
        promoted_mains    TYPE i,
      END OF gty_s_result.

    METHODS run
      RETURNING VALUE(re_s_result) TYPE gty_s_result
      RAISING
                cx_number_ranges
                cx_uuid_error
                zcx_cs02_import
                cx_sy_open_sql_db.

    METHODS check_row
      IMPORTING im_is_row       TYPE zcs02_imports
      RETURNING VALUE(re_error) TYPE string.

    METHODS create_from_row
      IMPORTING im_is_row TYPE zcs02_imports
      RAISING   cx_number_ranges cx_uuid_error.



  PRIVATE SECTION.
    TYPES:
      BEGIN OF gty_s_import,
        company       TYPE string,
        street        TYPE string,
        postcode      TYPE string,
        city          TYPE string,
        medium        TYPE string,
        value1        TYPE string,
        value2        TYPE string,
        contact_type  TYPE zcst2_contact_type,
        contact_value TYPE string,
        errors        TYPE string_table,
      END OF gty_s_import,
      BEGIN OF gty_s_customer,
        company_name TYPE zcs02_customers-company_name,
        customer_id  TYPE zcs02_customers-customer_id,
        is_new       TYPE abap_boolean,
      END OF gty_s_customer,
      BEGIN OF gty_s_address,
        customer_id TYPE zcs02_address-customer_id,
        street_key  TYPE string,
        postcode    TYPE zcs02_address-postcode,
        street      TYPE zcs02_address-street,
        city        TYPE zcs02_address-city,
        is_new      TYPE abap_boolean,
      END OF gty_s_address,
      BEGIN OF gty_s_contact,
        customer_id   TYPE zcs02_contact-customer_id,
        contact_type  TYPE zcs02_contact-contact_type,
        value_key     TYPE string,
        contact_value TYPE zcs02_contact-contact_value,
        is_new        TYPE abap_boolean,
      END OF gty_s_contact,



      gty_t_customer_ids TYPE HASHED TABLE OF zcs02_customers-customer_id
                        WITH UNIQUE KEY table_line,
      gty_t_customers    TYPE HASHED TABLE OF gty_s_customer
                        WITH UNIQUE KEY company_name,
      gty_t_addresses    TYPE HASHED TABLE OF gty_s_address
                        WITH UNIQUE KEY customer_id street_key postcode,
      gty_t_import       TYPE STANDARD TABLE OF gty_s_import
                        WITH EMPTY KEY,
      gty_t_contacts     TYPE HASHED TABLE OF gty_s_contact
                        WITH UNIQUE KEY customer_id contact_type value_key.

    DATA ia_s_settings TYPE zcs02_settings.

    METHODS:
      load_settings,

      read_lines_from_db
        RETURNING VALUE(re_t_lines) TYPE string_table,

      parse_line
        IMPORTING im_v_line       TYPE csequence
        RETURNING VALUE(re_s_row) TYPE gty_s_import,

      set_contact
        CHANGING ch_s_row TYPE gty_s_import
        RAISING  zcx_cs02_import,

      check_email
        CHANGING ch_s_row TYPE gty_s_import
        RAISING  zcx_cs02_import,

      check_length
        IMPORTING im_v_value      TYPE string
                  im_v_field_name TYPE string
                  im_v_target     TYPE simple
        CHANGING  ch_s_row        TYPE gty_s_import
        RAISING   zcx_cs02_import,

      check_lengths
        CHANGING ch_s_row TYPE gty_s_import
        RAISING  zcx_cs02_import,

      build_customers
        IMPORTING im_t_imports          TYPE gty_t_import
        RETURNING VALUE(re_t_customers) TYPE gty_t_customers,

      build_addresses
        IMPORTING im_t_imports          TYPE gty_t_import
                  im_t_customers        TYPE gty_t_customers
        RETURNING VALUE(re_t_addresses) TYPE gty_t_addresses,

      check_phone
        CHANGING ch_s_row TYPE gty_s_import
        RAISING  zcx_cs02_import,

      check_mandatory
        CHANGING ch_s_row TYPE gty_s_import
        RAISING
                 zcx_cs02_import,

      check_not_empty
        IMPORTING im_v_value      TYPE string
                  im_v_field_name TYPE string
        CHANGING  ch_s_row        TYPE gty_s_import
        RAISING   zcx_cs02_import,

      normalize_street
        IMPORTING im_v_street        TYPE string
        RETURNING VALUE(re_v_street) TYPE string,

      normalize_streets
        CHANGING ch_t_rows TYPE gty_t_import,

      mark_existing_customers
        CHANGING ch_t_customers TYPE gty_t_customers,

      mark_existing_addresses
        CHANGING ch_t_addresses TYPE gty_t_addresses,

      save_customers
        CHANGING ch_t_customers TYPE gty_t_customers
        RAISING  cx_number_ranges,

      save_addresses
        IMPORTING im_t_addresses TYPE gty_t_addresses
        RAISING   cx_uuid_error,

      build_contacts
        IMPORTING im_t_imports         TYPE gty_t_import
                  im_t_customers       TYPE gty_t_customers
        RETURNING VALUE(re_t_contacts) TYPE gty_t_contacts,

      mark_existing_contacts
        CHANGING ch_t_contacts TYPE gty_t_contacts,

      save_contacts
        IMPORTING im_t_contacts TYPE gty_t_contacts
        RAISING   cx_uuid_error,

      stage_errors
        IMPORTING im_t_errors     TYPE gty_t_import
                  im_t_customers  TYPE gty_t_customers
        RETURNING VALUE(re_t_ids) TYPE zif_cs02_import_badi=>gty_t_ids
        RAISING   cx_uuid_error,

      add_job_text
        IMPORTING im_o_log      TYPE REF TO if_bali_log
                  im_v_severity TYPE if_bali_constants=>ty_severity
                  im_v_text     TYPE csequence,

      call_badi
        IMPORTING im_s_result TYPE gty_s_result,

      delete_obsolete_contacts
        IMPORTING im_t_contacts       TYPE gty_t_contacts
                  im_t_customers      TYPE gty_t_customers
                  im_t_skip           TYPE gty_t_customer_ids
        RETURNING VALUE(re_v_deleted) TYPE i,

      delete_obsolete_addresses
        IMPORTING im_t_addresses      TYPE gty_t_addresses
                  im_t_customers      TYPE gty_t_customers
                  im_t_skip           TYPE gty_t_customer_ids
        RETURNING VALUE(re_v_deleted) TYPE i,

      get_skip_customers
        IMPORTING im_t_errors      TYPE gty_t_import
                  im_t_customers   TYPE gty_t_customers
        RETURNING VALUE(re_t_skip) TYPE gty_t_customer_ids,

      ensure_main_address
        IMPORTING im_t_customers       TYPE gty_t_customers
        RETURNING VALUE(re_v_promoted) TYPE i.

    DATA mv_source TYPE zcst2_source VALUE 'I'.

    METHODS to_import
      IMPORTING im_is_row       TYPE zcs02_imports
      RETURNING VALUE(re_s_row) TYPE gty_s_import.

ENDCLASS.

CLASS zcl_cs02_customer_import IMPLEMENTATION.

  METHOD if_apj_rt_exec_object~execute.

    DATA lv_text TYPE string.

    TRY.
        DATA(lo_log) = cl_bali_log=>create_with_header(
                         cl_bali_header_setter=>create( object    = 'ZCS02_IMPORT'
                                                        subobject = 'RUN' ) ).
      CATCH cx_bali_runtime INTO DATA(lx_bali).
        zcl_cs02_logger=>log_warning( |{ TEXT-001 } { lx_bali->get_text( ) }| ).
    ENDTRY.

    TRY.
        DATA(ls_result) = run( ).
        COMMIT WORK.

        MESSAGE i011(zcs02_import)
        WITH ls_result-new_customers ls_result-staged_errors
        INTO lv_text.

        add_job_text( im_o_log      = lo_log
                      im_v_severity = if_bali_constants=>c_severity_status
                      im_v_text     = lv_text ).
        IF ls_result-staged_errors > 0.

          MESSAGE i012(zcs02_import)
          WITH ls_result-staged_errors INTO lv_text.

          add_job_text( im_o_log      = lo_log
                        im_v_severity = if_bali_constants=>c_severity_warning
                        im_v_text     = lv_text ).
        ENDIF.
      CATCH cx_root INTO DATA(lx_error).
        ROLLBACK WORK.
        zcl_cs02_logger=>log_error( |{ TEXT-002 } { lx_error->get_text( ) }| ).
        COMMIT WORK.
        add_job_text( im_o_log      = lo_log
                      im_v_severity = if_bali_constants=>c_severity_error
                      im_v_text     = |{ TEXT-002 } { lx_error->get_text( ) }| ).
    ENDTRY.

    IF lo_log IS BOUND.
      TRY.
          cl_bali_log_db=>get_instance( )->save_log( log = lo_log
                                                     assign_to_current_appl_job = abap_true ).
        CATCH cx_bali_runtime INTO lx_bali.
          zcl_cs02_logger=>log_warning( |{ TEXT-003 } { lx_bali->get_text( ) }| ).
          COMMIT WORK.
      ENDTRY.
    ENDIF.

  ENDMETHOD.

  METHOD if_apj_dt_exec_object~get_parameters.
    CLEAR: et_parameter_def, et_parameter_val.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.

    TRY.
        DATA(ls_result) = run( ).
        COMMIT WORK.
      CATCH cx_root INTO DATA(lx_error).
        ROLLBACK WORK.
        zcl_cs02_logger=>log_error( |{ TEXT-002 } { lx_error->get_text( ) }| ).
        COMMIT WORK.
        out->write( |Import abgebrochen: { lx_error->get_text( ) }| ).
        RETURN.
    ENDTRY.

    out->write( |{ ls_result-lines_read } gelesen, { ls_result-valid } gut, | &&
                |{ ls_result-errors } fehlerhaft, { ls_result-customers } Kunden, | &&
                |davon { ls_result-new_customers } neu| ).

    out->write( |{ ls_result-addresses } Adressen, davon { ls_result-new_addresses } neu| ).

    out->write( |{ ls_result-contacts } Kontakte, davon { ls_result-new_contacts } neu| ).

    out->write( |{ ls_result-duplicates } Duplikate| ).

    out->write( |{ ls_result-deleted_addresses } Adressen wurden gelöscht| ).

    out->write( |{ ls_result-deleted_contacts } Kontakte wurden gelöscht| ).

    out->write( |{ ls_result-staged_errors } Zeilen in den Wartebereich| ).

    out->write( |{ ls_result-promoted_mains } Adressen zur Hauptadresse gemacht| ).

  ENDMETHOD.

  METHOD run.

    DATA lt_valid  TYPE gty_t_import.
    DATA lt_errors TYPE gty_t_import.
    DATA lt_postcodes TYPE zcl_cs02_postcode_fill=>gty_t_postcodes.

    load_settings( ).

    IF ia_s_settings-default_country IS INITIAL.

      RAISE EXCEPTION TYPE zcx_cs02_import
        EXPORTING
          textid   = zcx_cs02_import=>mandatory_field_empty
          mv_field = `DEFAULT_COUNTRY`.

    ENDIF.

    DATA(lt_lines) = read_lines_from_db( ).

    LOOP AT lt_lines INTO DATA(lv_line).

      DATA(ls_row) = parse_line( lv_line ).

      TRY.
          set_contact( CHANGING ch_s_row = ls_row ).
          check_email( CHANGING ch_s_row = ls_row ).
          check_lengths( CHANGING ch_s_row = ls_row ).
          check_mandatory( CHANGING ch_s_row = ls_row ).
          check_phone( CHANGING ch_s_row = ls_row ).
        CATCH zcx_cs02_import INTO DATA(lx_import).
          APPEND lx_import->get_text(  ) TO ls_row-errors.
      ENDTRY.

      IF ls_row-errors IS INITIAL.
        APPEND ls_row TO lt_valid.

        INSERT VALUE #(
          client   = sy-mandt
          country  = ia_s_settings-default_country
          postcode = ls_row-postcode
          city     = ls_row-city
        ) INTO TABLE lt_postcodes.

      ELSE.
        APPEND ls_row TO lt_errors.
      ENDIF.

    ENDLOOP.

    zcl_cs02_postcode_fill=>save_postcodes( im_t_postcodes = lt_postcodes ).

    normalize_streets( CHANGING ch_t_rows = lt_valid ).

    DATA(lt_customers) = build_customers( lt_valid ).
    mark_existing_customers( CHANGING ch_t_customers = lt_customers ).
    save_customers( CHANGING ch_t_customers = lt_customers ).

    DATA(lt_skip) = get_skip_customers( im_t_errors    = lt_errors
                                        im_t_customers = lt_customers ).

    DATA(lt_addresses) = build_addresses( im_t_imports = lt_valid im_t_customers = lt_customers ).
    mark_existing_addresses( CHANGING ch_t_addresses = lt_addresses ).
    re_s_result-deleted_addresses = delete_obsolete_addresses( im_t_addresses = lt_addresses
                                                               im_t_customers = lt_customers
                                                               im_t_skip = lt_skip ).
    save_addresses( lt_addresses ).

    re_s_result-promoted_mains = ensure_main_address( lt_customers ).

    DATA(lt_contacts) = build_contacts( im_t_imports = lt_valid im_t_customers = lt_customers ).
    mark_existing_contacts( CHANGING ch_t_contacts = lt_contacts ).
    re_s_result-deleted_contacts = delete_obsolete_contacts( im_t_contacts  = lt_contacts
                                                             im_t_customers = lt_customers
                                                             im_t_skip = lt_skip ).
    save_contacts( lt_contacts ).

    re_s_result-lines_read = lines( lt_lines ).
    re_s_result-valid      = lines( lt_valid ).
    re_s_result-errors     = lines( lt_errors ).
    re_s_result-customers  = lines( lt_customers ).
    re_s_result-new_customers = REDUCE i(   INIT n = 0
                                            FOR ls_customer IN lt_customers
                                            WHERE ( is_new = abap_true )
                                            NEXT n += 1 ).
    re_s_result-addresses     = lines( lt_addresses ).
    re_s_result-new_addresses = REDUCE i( INIT n = 0
                                          FOR ls_address IN lt_addresses
                                          WHERE ( is_new = abap_true )
                                          NEXT n += 1 ).
    re_s_result-contacts     = lines( lt_contacts ).
    re_s_result-new_contacts = REDUCE i( INIT n = 0
                                         FOR ls_contact IN lt_contacts
                                         WHERE ( is_new = abap_true )
                                         NEXT n += 1 ).
    re_s_result-error_ids = stage_errors(
                              im_t_errors    = lt_errors
                              im_t_customers = lt_customers
                            ).
    re_s_result-staged_errors = lines( re_s_result-error_ids ).

    re_s_result-duplicates = lines( lt_valid ) - re_s_result-new_addresses.

    call_badi( re_s_result ).

    zcl_cs02_logger=>log_info(  |{ TEXT-004 }: { re_s_result-lines_read } { TEXT-005 }, | &&
                                |{ re_s_result-new_customers } { TEXT-006 }, | &&
                                |{ re_s_result-new_addresses } { TEXT-007 }, | &&
                                |{ re_s_result-new_contacts } { TEXT-008 }, | &&
                                |{ re_s_result-duplicates } { TEXT-009 }, | &&
                                |{ re_s_result-deleted_addresses } { TEXT-010 }, | &&
                                |{ re_s_result-deleted_contacts } { TEXT-011 }, | &&
                                |{ re_s_result-staged_errors } { TEXT-012 }| ).
  ENDMETHOD.

  METHOD load_settings.

    SELECT
        SINGLE *
        FROM zcs02_settings
        INTO @ia_s_settings.
    IF sy-subrc <> 0.
      ia_s_settings-email_check_active = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD read_lines_from_db.

    SELECT
        FROM    ztl_00_casestudy
        FIELDS  ztl_00_casestudy~import
        INTO TABLE @re_t_lines.

  ENDMETHOD.

  METHOD parse_line.

    DATA(lv_line) = CONV string( im_v_line ).
    REPLACE ALL OCCURRENCES OF `"` IN lv_line WITH ``.

    SPLIT lv_line AT ';' INTO re_s_row-company
                              re_s_row-street
                              re_s_row-postcode
                              re_s_row-city
                              re_s_row-medium
                              re_s_row-value1
                              re_s_row-value2.

  ENDMETHOD.

  METHOD check_email.

    IF ch_s_row-contact_type <> 'E' OR ia_s_settings-email_check_active = abap_false.
      RETURN.
    ENDIF.

    DATA(lv_is_valid_email) = zcl_cs02_validator=>is_valid_email(
                                                im_v_email = ch_s_row-value1
                                                im_v_regex = ia_s_settings-email_regex ).

    IF lv_is_valid_email = abap_false.
      RAISE EXCEPTION TYPE zcx_cs02_import
        EXPORTING
          textid   = zcx_cs02_import=>invalid_email
          mv_value = ch_s_row-value1.
    ENDIF.

  ENDMETHOD.

  METHOD set_contact.

    CASE ch_s_row-medium.
      WHEN ``.
        ch_s_row-contact_type  = 'T'.
        ch_s_row-contact_value = |{ ch_s_row-value1 }/{ ch_s_row-value2 }|.
      WHEN `Telefax`.
        ch_s_row-contact_type = 'F'.
        ch_s_row-contact_value = |{ ch_s_row-value1 }/{ ch_s_row-value2 }|.
      WHEN `Email`.
        ch_s_row-contact_type = 'E'.
        ch_s_row-contact_value = ch_s_row-value1.
      WHEN OTHERS.
        ch_s_row-contact_value = |{ ch_s_row-value1 }/{ ch_s_row-value2 }|.
        RAISE EXCEPTION TYPE zcx_cs02_import
          EXPORTING
            textid   = zcx_cs02_import=>unknown_contact_type
            mv_value = ch_s_row-medium.
    ENDCASE.

  ENDMETHOD.

  METHOD check_length.

    DATA(lo_type) = CAST cl_abap_elemdescr( cl_abap_typedescr=>describe_by_data( im_v_target ) ).
    DATA(lv_max)  = lo_type->output_length.

    IF strlen( im_v_value ) > lv_max.
      RAISE EXCEPTION TYPE zcx_cs02_import
        EXPORTING
          textid   = zcx_cs02_import=>value_too_long
          mv_value = im_v_value
          mv_field = im_v_field_name.
    ENDIF.

  ENDMETHOD.

  METHOD check_lengths.

    DATA lv_company   TYPE zcst2_company_name.
    DATA lv_street    TYPE zcst2_street.
    DATA lv_contact   TYPE zcst2_contact_value.
    DATA lv_postcode  TYPE zcst2_postcode.
    DATA lv_city      TYPE zcst2_city.

    check_length(   EXPORTING   im_v_value      = ch_s_row-company
                                im_v_field_name = `COMPANY_NAME`
                                im_v_target     = lv_company
                    CHANGING    ch_s_row        = ch_s_row ).

    check_length(   EXPORTING   im_v_value      = ch_s_row-street
                                im_v_field_name = `STREET`
                                im_v_target     = lv_street
                    CHANGING    ch_s_row        = ch_s_row ).

    check_length(   EXPORTING   im_v_value      = ch_s_row-contact_value
                                im_v_field_name = `CONTACT_VALUE`
                                im_v_target     = lv_contact
                    CHANGING    ch_s_row        = ch_s_row ).

    check_length(   EXPORTING   im_v_value      = ch_s_row-postcode
                                im_v_field_name = `POSTCODE`
                                im_v_target     = lv_postcode
                    CHANGING    ch_s_row        = ch_s_row ).

    check_length(   EXPORTING   im_v_value      = ch_s_row-city
                                im_v_field_name = `CITY`
                                im_v_target     = lv_city
                    CHANGING    ch_s_row        = ch_s_row ).

  ENDMETHOD.

  METHOD build_customers.

    LOOP AT im_t_imports INTO DATA(ls_import).
      INSERT VALUE #( company_name = ls_import-company
                      is_new       = abap_true )
      INTO TABLE re_t_customers.
    ENDLOOP.

  ENDMETHOD.

  METHOD check_mandatory.

    check_not_empty( EXPORTING im_v_value      = ch_s_row-company
                               im_v_field_name = `COMPANY_NAME`
                     CHANGING  ch_s_row        = ch_s_row ).

    check_not_empty( EXPORTING im_v_value      = ch_s_row-street
                               im_v_field_name = `STREET`
                     CHANGING  ch_s_row        = ch_s_row ).

    check_not_empty( EXPORTING im_v_value      = ch_s_row-postcode
                               im_v_field_name = `POSTCODE`
                     CHANGING  ch_s_row        = ch_s_row ).

    check_not_empty( EXPORTING im_v_value      = ch_s_row-city
                               im_v_field_name = `CITY`
                     CHANGING  ch_s_row        = ch_s_row ).

  ENDMETHOD.

  METHOD check_not_empty.

    IF im_v_value IS INITIAL.
      RAISE EXCEPTION TYPE zcx_cs02_import
        EXPORTING
          textid   = zcx_cs02_import=>mandatory_field_empty
          mv_field = im_v_field_name.
    ENDIF.

  ENDMETHOD.

  METHOD check_phone.

    IF ch_s_row-contact_type <> 'T' AND ch_s_row-contact_type <> 'F'.
      RETURN.
    ENDIF.

    IF ch_s_row-value1 IS INITIAL.
      RAISE EXCEPTION TYPE zcx_cs02_import
        EXPORTING
          textid   = zcx_cs02_import=>invalid_contact_value
          mv_value = 'VALUE1'.
    ENDIF.

    IF ch_s_row-value2 IS INITIAL.
      RAISE EXCEPTION TYPE zcx_cs02_import
        EXPORTING
          textid   = zcx_cs02_import=>invalid_contact_value
          mv_value = 'VALUE2'.

    ENDIF.

  ENDMETHOD.

  METHOD normalize_streets.

    LOOP AT ch_t_rows ASSIGNING FIELD-SYMBOL(<ls_row>).
      <ls_row>-street = normalize_street( <ls_row>-street ).
    ENDLOOP.

  ENDMETHOD.

  METHOD normalize_street.

    re_v_street = im_v_street.

    re_v_street = replace( val = re_v_street pcre = `Stra(ß|ss)e` with = `Str.` occ = 0 ).
    re_v_street = replace( val = re_v_street pcre = `stra(ß|ss)e` with = `str.` occ = 0 ).

    re_v_street = condense( re_v_street ).

  ENDMETHOD.

  METHOD mark_existing_customers.

    IF ch_t_customers IS INITIAL.
      RETURN.
    ENDIF.

    SELECT customer_id, company_name
      FROM zcs02_customers
      FOR ALL ENTRIES IN @ch_t_customers
      WHERE company_name = @ch_t_customers-company_name
      INTO TABLE @DATA(lt_existing).

    LOOP AT lt_existing INTO DATA(ls_existing).
      ASSIGN ch_t_customers[ company_name = ls_existing-company_name ]
             TO FIELD-SYMBOL(<ls_customer>).
      IF sy-subrc = 0.
        <ls_customer>-customer_id = ls_existing-customer_id.
        <ls_customer>-is_new      = abap_false.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD save_customers.

    DATA lt_customers   TYPE STANDARD TABLE OF zcs02_customers WITH EMPTY KEY.
    DATA lv_now         TYPE timestampl.

    GET TIME STAMP FIELD lv_now.
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    LOOP AT ch_t_customers ASSIGNING FIELD-SYMBOL(<ls_customer>)
       WHERE is_new = abap_true.

      <ls_customer>-customer_id = zcl_cs02_number_generator=>get_customer_number( ).

      APPEND VALUE #( customer_id           = <ls_customer>-customer_id
                      company_name          = <ls_customer>-company_name
                      created_by            = lv_user
                      created_at            = lv_now
                      last_changed_by       = lv_user
                      last_changed_at       = lv_now
                      local_last_changed_at = lv_now )
                      TO lt_customers.
    ENDLOOP.

    INSERT zcs02_customers FROM TABLE @lt_customers.

  ENDMETHOD.

  METHOD build_addresses.

    LOOP AT im_t_imports INTO DATA(ls_import).
      DATA(ls_customer) = im_t_customers[ company_name = ls_import-company ].
      INSERT VALUE #( customer_id = ls_customer-customer_id
                      street_key  = to_lower( ls_import-street )
                      postcode    = ls_import-postcode
                      street      = ls_import-street
                      city        = ls_import-city
                      is_new      = abap_true )
                      INTO TABLE re_t_addresses.
    ENDLOOP.

  ENDMETHOD.

  METHOD mark_existing_addresses.

    IF ch_t_addresses IS INITIAL.
      RETURN.
    ENDIF.

    SELECT customer_id, street, postcode
      FROM zcs02_address
      FOR ALL ENTRIES IN @ch_t_addresses
      WHERE customer_id = @ch_t_addresses-customer_id
      INTO TABLE @DATA(lt_existing).

    LOOP AT lt_existing INTO DATA(ls_existing).

      ASSIGN ch_t_addresses[ customer_id = ls_existing-customer_id
                             street_key  = to_lower( ls_existing-street )
                             postcode    = ls_existing-postcode ]
             TO FIELD-SYMBOL(<ls_address>).
      IF sy-subrc = 0.
        <ls_address>-is_new = abap_false.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD save_addresses.

    DATA lt_addresses TYPE STANDARD TABLE OF zcs02_address WITH EMPTY KEY.
    DATA lt_main      TYPE HASHED TABLE OF zcs02_address-customer_id WITH UNIQUE KEY table_line.
    DATA lv_now       TYPE timestampl.

    IF im_t_addresses IS INITIAL.
      RETURN.
    ENDIF.

    SELECT customer_id
      FROM zcs02_address
      FOR ALL ENTRIES IN @im_t_addresses
      WHERE customer_id = @im_t_addresses-customer_id
        AND is_main  = @abap_true
      INTO TABLE @lt_main.

    GET TIME STAMP FIELD lv_now.
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    LOOP AT im_t_addresses INTO DATA(ls_address) WHERE is_new = abap_true.

      INSERT ls_address-customer_id INTO TABLE lt_main.
      DATA(lv_is_main) = xsdbool( sy-subrc = 0 ).

      APPEND VALUE #( address_id            = cl_system_uuid=>create_uuid_x16_static( )
                      customer_id           = ls_address-customer_id
                      street                = ls_address-street
                      postcode              = ls_address-postcode
                      city                  = ls_address-city
                      country               = ia_s_settings-default_country
                      is_main               = lv_is_main
                      source                = mv_source
                      created_by            = lv_user
                      created_at            = lv_now
                      last_changed_by       = lv_user
                      last_changed_at       = lv_now
                      local_last_changed_at = lv_now ) TO lt_addresses.
    ENDLOOP.

    INSERT zcs02_address FROM TABLE @lt_addresses.

  ENDMETHOD.

  METHOD build_contacts.

    LOOP AT im_t_imports INTO DATA(ls_import).

      DATA(ls_customer) = im_t_customers[ company_name = ls_import-company ].
      INSERT VALUE #( customer_id   = ls_customer-customer_id
                      contact_type  = ls_import-contact_type
                      value_key     = to_lower( ls_import-contact_value )
                      contact_value = ls_import-contact_value
                      is_new        = abap_true )
                      INTO TABLE re_t_contacts.
    ENDLOOP.

  ENDMETHOD.

  METHOD mark_existing_contacts.

    IF ch_t_contacts IS INITIAL.
      RETURN.
    ENDIF.

    SELECT customer_id, contact_type, contact_value
      FROM zcs02_contact
      FOR ALL ENTRIES IN @ch_t_contacts
      WHERE customer_id = @ch_t_contacts-customer_id
      INTO TABLE @DATA(lt_existing).

    LOOP AT lt_existing INTO DATA(ls_existing).
      ASSIGN ch_t_contacts[ customer_id  = ls_existing-customer_id
                            contact_type = ls_existing-contact_type
                            value_key    = to_lower( ls_existing-contact_value ) ]
             TO FIELD-SYMBOL(<ls_contact>).
      IF sy-subrc = 0.
        <ls_contact>-is_new = abap_false.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD save_contacts.

    TYPES: BEGIN OF lty_s_fav,
             customer_id  TYPE zcs02_contact-customer_id,
             contact_type TYPE zcs02_contact-contact_type,
           END OF lty_s_fav.

    DATA lt_contacts TYPE STANDARD TABLE OF zcs02_contact WITH EMPTY KEY.
    DATA lt_favorite TYPE HASHED TABLE OF lty_s_fav WITH UNIQUE KEY customer_id contact_type.
    DATA lv_now      TYPE timestampl.

    IF im_t_contacts IS INITIAL.
      RETURN.
    ENDIF.

    SELECT customer_id, contact_type
      FROM zcs02_contact
      FOR ALL ENTRIES IN @im_t_contacts
      WHERE customer_id = @im_t_contacts-customer_id
        AND is_favorite = @abap_true
      INTO CORRESPONDING FIELDS OF TABLE @lt_favorite.

    GET TIME STAMP FIELD lv_now.
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    LOOP AT im_t_contacts INTO DATA(ls_contact) WHERE is_new = abap_true.

      INSERT VALUE #( customer_id  = ls_contact-customer_id
                      contact_type = ls_contact-contact_type ) INTO TABLE lt_favorite.
      DATA(lv_is_favorite) = xsdbool( sy-subrc = 0 ).

      APPEND VALUE #( contact_id            = cl_system_uuid=>create_uuid_x16_static( )
                      customer_id           = ls_contact-customer_id
                      contact_type          = ls_contact-contact_type
                      contact_value         = ls_contact-contact_value
                      is_favorite           = lv_is_favorite
                      source                = mv_source
                      created_by            = lv_user
                      created_at            = lv_now
                      last_changed_by       = lv_user
                      last_changed_at       = lv_now
                      local_last_changed_at = lv_now )
                      TO lt_contacts.

    ENDLOOP.

    INSERT zcs02_contact FROM TABLE @lt_contacts.

  ENDMETHOD.

  METHOD stage_errors.

    TYPES: BEGIN OF lty_s_key,
             company_name  TYPE zcs02_imports-company_name,
             street        TYPE zcs02_imports-street,
             contact_value TYPE zcs02_imports-contact_value,
           END OF lty_s_key.

    DATA lt_open    TYPE HASHED TABLE OF lty_s_key
                    WITH UNIQUE KEY company_name street contact_value.
    DATA lt_imports TYPE STANDARD TABLE OF zcs02_imports WITH EMPTY KEY.
    DATA lv_now     TYPE timestampl.

    IF im_t_errors IS INITIAL.
      RETURN.
    ENDIF.

    SELECT DISTINCT company_name, street, contact_value
      FROM zcs02_imports
      INTO CORRESPONDING FIELDS OF TABLE @lt_open.

    GET TIME STAMP FIELD lv_now.
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    LOOP AT im_t_errors INTO DATA(ls_error).

      INSERT VALUE #( company_name  = ls_error-company
                      street        = ls_error-street
                      contact_value = ls_error-contact_value )
                      INTO TABLE lt_open.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      APPEND VALUE #( import_id             = cl_system_uuid=>create_uuid_x16_static( )
                      customer_id           = VALUE #( im_t_customers[ company_name = ls_error-company ]-customer_id OPTIONAL )
                      company_name          = ls_error-company
                      street                = ls_error-street
                      postcode              = ls_error-postcode
                      city                  = ls_error-city
                      contact_type          = ls_error-contact_type
                      contact_value         = ls_error-contact_value
                      error_text            = concat_lines_of( table = ls_error-errors sep = `; ` )
                      is_processed          = abap_false
                      created_by            = lv_user
                      created_at            = lv_now
                      last_changed_by       = lv_user
                      last_changed_at       = lv_now
                      local_last_changed_at = lv_now )
                      TO lt_imports.

      zcl_cs02_logger=>log_warning( |{ ls_error-company }: { concat_lines_of( table = ls_error-errors sep = `; ` ) }| ).

    ENDLOOP.

    INSERT zcs02_imports FROM TABLE @lt_imports.
    re_t_ids = VALUE #( FOR ls_import IN lt_imports ( ls_import-import_id ) ).

  ENDMETHOD.

  METHOD add_job_text.

    IF im_o_log IS NOT BOUND.
      RETURN.
    ENDIF.

    TRY.
        im_o_log->add_item( cl_bali_free_text_setter=>create( severity = im_v_severity
                                                            text     = CONV #( im_v_text ) ) ).
      CATCH cx_bali_runtime.
    ENDTRY.

  ENDMETHOD.

  METHOD call_badi.

    DATA lo_badi TYPE REF TO  zcs02_badi_import.

    GET BADI lo_badi.

    CALL BADI lo_badi->after_import
      EXPORTING
        im_v_new_addresses = im_s_result-new_addresses
        im_v_duplicates    = im_s_result-duplicates
        im_t_error_ids     = im_s_result-error_ids.

  ENDMETHOD.

  METHOD delete_obsolete_contacts.

    DATA lt_delete      TYPE STANDARD TABLE OF zcs02_contact WITH EMPTY KEY.
    DATA lv_text TYPE string.

    IF im_t_customers IS INITIAL.
      RETURN.
    ENDIF.

    SELECT contact_id, customer_id, contact_type, contact_value
      FROM zcs02_contact
      FOR ALL ENTRIES IN @im_t_customers
      WHERE customer_id = @im_t_customers-customer_id
        AND source      = @zif_cs02_constants=>gc_source-import
      INTO TABLE @DATA(lt_existing).

    LOOP AT lt_existing INTO DATA(ls_existing).

      IF line_exists( im_t_skip[ table_line = ls_existing-customer_id ] ).
        CONTINUE.
      ENDIF.

      IF line_exists( im_t_contacts[ customer_id  = ls_existing-customer_id
                                     contact_type = ls_existing-contact_type
                                     value_key    = to_lower( ls_existing-contact_value ) ] ).
        CONTINUE.
      ENDIF.

      APPEND VALUE #( contact_id = ls_existing-contact_id ) TO lt_delete.

      MESSAGE i013(zcs02_import)
      WITH ls_existing-customer_id ls_existing-contact_type ls_existing-contact_value
      INTO lv_text.

      zcl_cs02_logger=>log_info( lv_text ).

    ENDLOOP.

    IF lt_delete IS NOT INITIAL.
      DELETE zcs02_contact FROM TABLE @lt_delete.
    ENDIF.

    re_v_deleted = lines( lt_delete ).

  ENDMETHOD.

  METHOD delete_obsolete_addresses.

    DATA lt_delete      TYPE STANDARD TABLE OF zcs02_address WITH EMPTY KEY.

    DATA lv_text TYPE string.

    IF im_t_customers IS INITIAL.
      RETURN.
    ENDIF.

    SELECT address_id, customer_id, street, postcode, city
      FROM zcs02_address
      FOR ALL ENTRIES IN @im_t_customers
      WHERE customer_id = @im_t_customers-customer_id
        AND source      = @zif_cs02_constants=>gc_source-import
      INTO TABLE @DATA(lt_existing).

    LOOP AT lt_existing INTO DATA(ls_existing).

      IF line_exists( im_t_skip[ table_line = ls_existing-customer_id ] ).
        CONTINUE.
      ENDIF.

      IF line_exists( im_t_addresses[ customer_id = ls_existing-customer_id
                                      street_key  = to_lower( ls_existing-street )
                                      postcode    = ls_existing-postcode ] ).
        CONTINUE.
      ENDIF.

      APPEND VALUE #( address_id = ls_existing-address_id ) TO lt_delete.

      MESSAGE i014(zcs02_import)
      WITH ls_existing-customer_id ls_existing-street ls_existing-postcode ls_existing-city
      INTO lv_text.

      zcl_cs02_logger=>log_info( lv_text ).

    ENDLOOP.

    IF lt_delete IS NOT INITIAL.
      DELETE zcs02_address FROM TABLE @lt_delete.
    ENDIF.

    re_v_deleted = lines( lt_delete ).

  ENDMETHOD.

  METHOD get_skip_customers.

    DATA lv_customer_id TYPE zcs02_customers-customer_id.

    LOOP AT im_t_errors INTO DATA(ls_error).

      lv_customer_id = VALUE #( im_t_customers[ company_name = ls_error-company ]-customer_id OPTIONAL ).

      IF lv_customer_id IS NOT INITIAL.
        INSERT lv_customer_id INTO TABLE re_t_skip.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD ensure_main_address.

    DATA lt_with_main TYPE HASHED TABLE OF zcs02_address-customer_id WITH UNIQUE KEY table_line.
    DATA lv_now       TYPE timestampl.
    DATA lv_text      TYPE string.

    IF im_t_customers IS INITIAL.
      RETURN.
    ENDIF.

    SELECT address_id, customer_id, street, postcode, is_main, created_at
      FROM zcs02_address
      FOR ALL ENTRIES IN @im_t_customers
      WHERE customer_id = @im_t_customers-customer_id
      INTO TABLE @DATA(lt_addresses).

    SORT lt_addresses BY customer_id created_at address_id.

    LOOP AT lt_addresses INTO DATA(ls_address) WHERE is_main = abap_true.
      INSERT ls_address-customer_id INTO TABLE lt_with_main.
    ENDLOOP.

    GET TIME STAMP FIELD lv_now.
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    LOOP AT lt_addresses INTO ls_address WHERE is_main = abap_false.

      INSERT ls_address-customer_id INTO TABLE lt_with_main.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      UPDATE zcs02_address
        SET is_main               = @abap_true,
            last_changed_by       = @lv_user,
            last_changed_at       = @lv_now,
            local_last_changed_at = @lv_now
        WHERE address_id = @ls_address-address_id.

      re_v_promoted += 1.

      MESSAGE i027(zcs02_import)
        WITH ls_address-customer_id ls_address-street ls_address-postcode
        INTO lv_text.
      zcl_cs02_logger=>log_info( lv_text ).

    ENDLOOP.

  ENDMETHOD.

  METHOD check_row.

    load_settings(  ).


    DATA(ls_row) = to_import( im_is_row ).

    IF ls_row-contact_type <> 'E' AND ls_row-contact_type <> 'T' AND ls_row-contact_type <> 'F'.
      re_error = 'Contact type must be E, F or T'.
      RETURN.
    ENDIF.
    TRY.
        check_email( CHANGING ch_s_row = ls_row ).
        check_lengths(  CHANGING ch_s_row = ls_row ).
        check_mandatory( CHANGING ch_s_row = ls_row ).
        check_phone( CHANGING ch_s_row = ls_row ).
      CATCH cx_root INTO DATA(lx_error).
        re_error = lx_error->get_text(  ).
    ENDTRY.

  ENDMETHOD.

  METHOD create_from_row.

    load_settings(  ).

    mv_source = gc_source-manual.

    DATA(lt_rows) = VALUE gty_t_import( ( to_import( im_is_row ) ) ).
    normalize_streets( CHANGING ch_t_rows = lt_rows ).

    zcl_cs02_postcode_fill=>save_postcodes( im_t_postcodes = VALUE #(
    ( client = sy-mandt country = ia_s_settings-default_country
    postcode = lt_rows[ 1 ]-postcode city = lt_rows[ 1 ]-city ) ) ).

    DATA(lt_customers) = build_customers( lt_rows ).
    mark_existing_customers( CHANGING ch_t_customers = lt_customers ).
    save_customers( CHANGING ch_t_customers = lt_customers ).

    DATA(lt_addresses) = build_addresses( im_t_customers = lt_customers im_t_imports = lt_rows ).
    mark_existing_addresses( CHANGING ch_t_addresses = lt_addresses ).
    save_addresses( lt_addresses ).

    DATA(lt_contacts) = build_contacts( im_t_customers = lt_customers im_t_imports = lt_rows ).
    mark_existing_contacts( CHANGING ch_t_contacts = lt_contacts ).
    save_contacts( lt_contacts ).

  ENDMETHOD.

  METHOD to_import.

    re_s_row = VALUE #( company = im_is_row-company_name
                        street = im_is_row-street
                        postcode = im_is_row-postcode
                        city = im_is_row-city
                        contact_type = im_is_row-contact_type
                        contact_value = im_is_row-contact_value ).

    IF re_s_row-contact_type = 'E'.
      re_s_row-value1 = re_s_row-contact_value.
    ELSE.
      SPLIT re_s_row-contact_value AT '/' INTO re_s_row-value1 re_s_row-value2.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
