CLASS zcl_cs02_plz_ws_test DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    METHODS get_city
      IMPORTING im_v_plz         TYPE string
                io_out           TYPE REF TO if_oo_adt_classrun_out
      RETURNING VALUE(re_v_city) TYPE string.
ENDCLASS.

CLASS zcl_cs02_plz_ws_test IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
*    " bekannte PLZ, andere Stadt, unbekannte PLZ
*    DATA(lt_plz) = VALUE string_table( ( `22159` ) ( `80331` ) ( `46487` ) ( `99999` ) ).
*
*    LOOP AT lt_plz INTO DATA(lv_plz).
*      DATA(lv_city) = get_city( im_v_plz = lv_plz  io_out = out ).
*      out->write( |{ lv_plz } -> { COND string( WHEN lv_city IS INITIAL THEN '(nichts gefunden)' ELSE lv_city ) }| ).
*      out->write( `---` ).
*    ENDLOOP.
*

*    DELETE FROM zcs02_exch_rate.
*    out->write( |{ sy-dbcnt } Kurse gelöscht| ).

  ENDMETHOD.

  METHOD get_city.
    TRY.
        DATA(lo_dest) = cl_http_destination_provider=>create_by_url(
                          |https://api.zippopotam.us/de/{ im_v_plz }| ).
        DATA(lo_client) = cl_web_http_client_manager=>create_by_http_destination( lo_dest ).
        DATA(lo_resp)   = lo_client->execute( if_web_http_client=>get ).

        DATA(ls_status) = lo_resp->get_status( ).
        DATA(lv_json)   = lo_resp->get_text( ).
        io_out->write( |HTTP { ls_status-code } { ls_status-reason }| ).
        io_out->write( lv_json ).

        IF ls_status-code = 200.
          FIND REGEX `"place name":\s*"([^"]+)"` IN lv_json SUBMATCHES re_v_city.
        ENDIF.

        lo_client->close( ).

      CATCH cx_http_dest_provider_error INTO DATA(lx_dest).
        io_out->write( |Destination-Fehler: { lx_dest->get_text( ) }| ).
      CATCH cx_web_http_client_error INTO DATA(lx_http).
        io_out->write( |HTTP-Fehler: { lx_http->get_text( ) }| ).
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
