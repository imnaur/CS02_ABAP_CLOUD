CLASS zcl_cs02_postcode_service DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .

    CLASS-METHODS check_postcode
  IMPORTING
    im_v_postcode TYPE string
    im_v_city     TYPE string
  RETURNING
    VALUE(re_v_status) TYPE string.


  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_cs02_postcode_service IMPLEMENTATION.


 METHOD if_oo_adt_classrun~main.

  TYPES: BEGIN OF ty_place,
           postal_code TYPE string,
           name        TYPE string,
         END OF ty_place.

  DATA lt_places TYPE STANDARD TABLE OF ty_place
                 WITH EMPTY KEY.

  DATA lt_postcodes TYPE
    zcl_cs02_postcode_fill=>gty_t_postcodes.

  DATA(lv_page) = 1.
  DATA(lv_total_pages) = 1.
  DATA lv_total_count TYPE i.
  DATA lv_received TYPE i.
  DATA lv_skipped TYPE i.

  TRY.

      " Alle Seiten abrufen
      WHILE lv_page <= lv_total_pages.

        DATA(lo_dest) =
          cl_http_destination_provider=>create_by_url(
            |https://openplzapi.org/de/Localities?postalCode=%5E%5B0-9%5D&page={ lv_page }&pageSize=50| ).

        DATA(lo_client) =
          cl_web_http_client_manager=>create_by_http_destination(
            lo_dest ).

        " JSON anfordern
        lo_client->get_http_request( )->set_header_field(
          i_name  = 'Accept'
          i_value = 'application/json' ).

        DATA(lo_resp) = lo_client->execute(
          if_web_http_client=>get ).

        DATA(ls_status) = lo_resp->get_status( ).
        DATA(lv_json) = lo_resp->get_text( ).

        " HTTP-Status prüfen
        IF ls_status-code <> 200.

          lo_client->close( ).

          out->write(
            |HTTP-Fehler: { ls_status-code }| ).

          RETURN.

        ENDIF.

        " Gesamtanzahl ermitteln
        IF lv_page = 1.

          lv_total_pages = CONV i(
            lo_resp->get_header_field(
              i_name = 'x-total-pages' ) ).

          lv_total_count = CONV i(
            lo_resp->get_header_field(
              i_name = 'x-total-count' ) ).

          out->write(
            |Anzahl Seiten: { lv_total_pages }| ).

          out->write(
            |Anzahl Orte gesamt: { lv_total_count }| ).

        ENDIF.

        lo_client->close( ).

        " JSON konvertieren
        CLEAR lt_places.

        xco_cp_json=>data->from_string( lv_json
          )->apply( VALUE #(
            ( xco_cp_json=>transformation->camel_case_to_underscore )
          ) )->write_to( REF #( lt_places ) ).

        lv_received = lv_received + lines( lt_places ).

        " PLZ-Daten sammeln
        LOOP AT lt_places INTO DATA(ls_place).

          IF strlen( ls_place-postal_code ) <> 5
            OR ls_place-postal_code CN '0123456789'
            OR ls_place-name IS INITIAL
            OR strlen( ls_place-name ) > 30.

            lv_skipped = lv_skipped + 1.

            CONTINUE.

          ENDIF.

          INSERT VALUE #(
            client   = sy-mandt
            country  = 'DE'
            postcode = ls_place-postal_code
            city     = ls_place-name
          ) INTO TABLE lt_postcodes.

        ENDLOOP.

        out->write(
          |Seite { lv_page } von { lv_total_pages }| ).

        lv_page = lv_page + 1.

      ENDWHILE.

      " Vollständigkeit prüfen
      IF lv_received <> lv_total_count
        OR lt_postcodes IS INITIAL.

        out->write( 'PLZ-Import abgebrochen.' ).

        RETURN.

      ENDIF.

      " PLZ-Daten speichern
      zcl_cs02_postcode_fill=>save_postcodes(
        im_t_postcodes = lt_postcodes ).

      COMMIT WORK.

      out->write(
        |Anzahl PLZ-Einträge: { lines( lt_postcodes ) }| ).

      out->write(
        |Übersprungene Einträge: { lv_skipped }| ).

      out->write( 'PLZ-Import abgeschlossen.' ).

    CATCH cx_http_dest_provider_error INTO DATA(lx_dest).
      out->write( lx_dest->get_text( ) ).

    CATCH cx_web_http_client_error INTO DATA(lx_http).
      out->write( lx_http->get_text( ) ).

    CATCH cx_sy_open_sql_db INTO DATA(lx_db).
      ROLLBACK WORK.
      out->write( lx_db->get_text( ) ).

  ENDTRY.

ENDMETHOD.
  METHOD check_postcode.

  TYPES: BEGIN OF ty_place,
           postal_code TYPE string,
           name        TYPE string,
         END OF ty_place.

  DATA lt_places TYPE STANDARD TABLE OF ty_place
                 WITH EMPTY KEY.

  DATA(lv_page) = 1.
  DATA(lv_total_pages) = 1.
  DATA(lv_postcode) = condense( im_v_postcode ).
  DATA(lv_city) = to_upper( condense( im_v_city ) ).

  re_v_status = 'UNAVAILABLE'.

  " Eingaben prüfen
  IF strlen( lv_postcode ) <> 5
    OR lv_postcode CN '0123456789'
    OR lv_city IS INITIAL.

    re_v_status = 'INVALID'.
    RETURN.

  ENDIF.

  TRY.

      " Alle Seiten abrufen
      WHILE lv_page <= lv_total_pages.

        DATA(lo_dest) =
          cl_http_destination_provider=>create_by_url(
            |https://openplzapi.org/de/Localities?postalCode=%5E{ lv_postcode }%24&page={ lv_page }&pageSize=50| ).

        DATA(lo_client) =
          cl_web_http_client_manager=>create_by_http_destination(
            lo_dest ).

        lo_client->get_http_request( )->set_header_field(
          i_name  = 'Accept'
          i_value = 'application/json' ).

        DATA(lo_resp) = lo_client->execute(
          if_web_http_client=>get ).

        DATA(ls_status) = lo_resp->get_status( ).
        DATA(lv_json) = lo_resp->get_text( ).

        " HTTP-Status prüfen
        IF ls_status-code <> 200.
          lo_client->close( ).
          RETURN.
        ENDIF.

        " Seitenanzahl ermitteln
        IF lv_page = 1.

          DATA(lv_pages_header) = lo_resp->get_header_field(
            i_name = 'x-total-pages' ).

          IF lv_pages_header IS INITIAL.
            lo_client->close( ).
            RETURN.
          ENDIF.

          lv_total_pages = lv_pages_header.

        ENDIF.

        lo_client->close( ).

        " JSON konvertieren
        CLEAR lt_places.

        xco_cp_json=>data->from_string( lv_json
          )->apply( VALUE #(
            ( xco_cp_json=>transformation->camel_case_to_underscore )
          ) )->write_to( REF #( lt_places ) ).

        " PLZ und Ort vergleichen
        LOOP AT lt_places INTO DATA(ls_place).

          IF ls_place-postal_code = lv_postcode
            AND to_upper( condense( ls_place-name ) ) = lv_city.

            re_v_status = 'VALID'.
            RETURN.

          ENDIF.

        ENDLOOP.

        lv_page = lv_page + 1.

      ENDWHILE.

      " Kein passender Ort gefunden
      re_v_status = 'INVALID'.

    CATCH cx_root.

      " Technischer Fehler
      re_v_status = 'UNAVAILABLE'.

  ENDTRY.

ENDMETHOD.

ENDCLASS.
