CLASS zcl_cs02_ecb_rates DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

    CONSTANTS:
      gc_base_url  TYPE string      VALUE `https://api.frankfurter.dev/v1/`,
      gc_rate_type TYPE zcst2_kurst VALUE 'EURX'.

    TYPES: BEGIN OF gty_s_result,
             read  TYPE i,
             saved TYPE i,
           END OF gty_s_result,
           gty_t_rates TYPE STANDARD TABLE OF zcs02_exch_rate WITH EMPTY KEY.

    METHODS:
      load
        IMPORTING im_v_url           TYPE string
        RETURNING VALUE(re_s_result) TYPE gty_s_result
        RAISING   cx_http_dest_provider_error
                  cx_web_http_client_error,
      load_auto
        RETURNING VALUE(re_s_result) TYPE gty_s_result
        RAISING   cx_http_dest_provider_error
                  cx_web_http_client_error.

  PRIVATE SECTION.
    METHODS fetch_data
      IMPORTING im_v_url         TYPE string
      RETURNING VALUE(re_v_data) TYPE xstring
      RAISING   cx_http_dest_provider_error
                cx_web_http_client_error.

    METHODS parse_json
      IMPORTING im_v_data         TYPE xstring
      RETURNING VALUE(re_t_rates) TYPE gty_t_rates.

ENDCLASS.

CLASS zcl_cs02_ecb_rates IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    TRY.
        DATA(ls_result) = load_auto( ).
        out->write( |EZB-Kurse: { ls_result-read } gelesen, { ls_result-saved } gespeichert| ).

      CATCH cx_http_dest_provider_error cx_web_http_client_error INTO DATA(lx).
        zcl_cs02_logger=>log_error( |EZB-Kurse: Abruf fehlgeschlagen - { lx->get_text( ) }| ).
        out->write( |Fehler beim Abruf: { lx->get_text( ) }| ).

    ENDTRY.

  ENDMETHOD.

  METHOD load.

    DATA(lt_rates) = parse_json( fetch_data( im_v_url ) ).
    re_s_result-read = lines( lt_rates ).

    IF lt_rates IS NOT INITIAL.
      MODIFY zcs02_exch_rate FROM TABLE @lt_rates.
      re_s_result-saved = sy-dbcnt.
    ENDIF.

    IF re_s_result-read = 0.
      zcl_cs02_logger=>log_warning( |EZB-Kurse: keine Kurse in { im_v_url } gefunden| ).
    ELSE.
      zcl_cs02_logger=>log_info( |EZB-Kurse geladen: { re_s_result-read } gelesen, { re_s_result-saved } gespeichert| ).
    ENDIF.

  ENDMETHOD.

  METHOD load_auto.

    SELECT SINGLE @abap_true FROM zcs02_exch_rate
      WHERE kurst = @gc_rate_type
      INTO @DATA(lv_exists).

    IF lv_exists = abap_true.
      re_s_result = load( |{ gc_base_url }latest?base=EUR| ).
    ELSE.
      DATA(lv_from) = CONV d( cl_abap_context_info=>get_system_date( ) - 90 ).
      re_s_result = load( |{ gc_base_url }{ lv_from DATE = ISO }..?base=EUR| ).
    ENDIF.

  ENDMETHOD.

  METHOD fetch_data.

    DATA(lo_dest)   = cl_http_destination_provider=>create_by_url( im_v_url ).
    DATA(lo_client) = cl_web_http_client_manager=>create_by_http_destination( lo_dest ).
    DATA(lo_resp)   = lo_client->execute( if_web_http_client=>get ).

    DATA(ls_status) = lo_resp->get_status( ).
    IF ls_status-code <> 200.
      zcl_cs02_logger=>log_error( |EZB-Kurse: HTTP { ls_status-code } { ls_status-reason }| ).
    ENDIF.

    re_v_data = lo_resp->get_binary( ).
    lo_client->close( ).

  ENDMETHOD.

  METHOD parse_json.

    DATA: lv_date TYPE d,
          lv_elem TYPE string,
          lv_name TYPE string.

    DATA(lo_reader) = cl_sxml_string_reader=>create( im_v_data ).

    DO.
      DATA(lo_node) = lo_reader->read_next_node( ).
      IF lo_node IS INITIAL.
        EXIT.
      ENDIF.

      CASE lo_node->type.

        WHEN if_sxml_node=>co_nt_element_open.

          DATA(lo_open) = CAST if_sxml_open_element( lo_node ).
          lv_elem = lo_open->qname-name.
          CLEAR lv_name.

          LOOP AT lo_open->get_attributes( ) INTO DATA(lo_attr).

            IF lo_attr->qname-name = 'name'.
              lv_name = lo_attr->get_value( ).

            ENDIF.
          ENDLOOP.

          IF lv_elem = 'object' AND matches( val = lv_name pcre = `^\d{4}-\d{2}-\d{2}$` ).
            lv_date = replace( val = lv_name sub = `-` with = `` occ = 0 ).
          ENDIF.

        WHEN if_sxml_node=>co_nt_value.
          DATA(lv_value) = CAST if_sxml_value_node( lo_node )->get_value( ).

          IF lv_elem = 'str' AND lv_name = 'date'.
            lv_date = replace( val = lv_value sub = `-` with = `` occ = 0 ).

                    ELSEIF lv_elem = 'num' AND matches( val = lv_name pcre = `^[A-Z]{3}$` ).
            TRY.

                DATA(lv_rate)  = CONV decfloat34( lv_value ).
                DATA(lv_tfact) = 1.
                WHILE lv_rate >= 10000.
                  lv_rate  = lv_rate / 10.
                  lv_tfact = lv_tfact * 10.
                ENDWHILE.

                APPEND VALUE #( kurst = gc_rate_type
                                fcurr = 'EUR'
                                tcurr = lv_name
                                gdatu = lv_date
                                ukurs = lv_rate
                                ffact = 1
                                tfact = lv_tfact ) TO re_t_rates.

              CATCH cx_sy_conversion_error.
                zcl_cs02_logger=>log_warning( |EZB-Kurse: Kurs { lv_name } = { lv_value } nicht übernommen| ).

            ENDTRY.

          ENDIF.

      ENDCASE.

    ENDDO.

  ENDMETHOD.

ENDCLASS.
