CLASS zcl_cs02_postcode_fill DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    " PLZ-Tabellentyp für den Import
    TYPES gty_t_postcodes TYPE SORTED TABLE OF zcs02_postcode
      WITH UNIQUE KEY client country postcode city.

    " PLZ-Daten speichern
    CLASS-METHODS save_postcodes
      IMPORTING im_t_postcodes TYPE gty_t_postcodes.

ENDCLASS.


CLASS zcl_cs02_postcode_fill IMPLEMENTATION.

  METHOD save_postcodes.

    " PLZ-Daten speichern
    IF im_t_postcodes IS NOT INITIAL.

      TRY.

          INSERT zcs02_postcode FROM TABLE @im_t_postcodes
            ACCEPTING DUPLICATE KEYS.

          " Ergebnis sichern
          DATA(lv_subrc) = sy-subrc.
          DATA(lv_inserted) = sy-dbcnt.
          DATA(lv_duplicates) = lines( im_t_postcodes )
                                - lv_inserted.

          " Ergebnis protokollieren
          IF lv_subrc = 0.

            zcl_cs02_logger=>log_info(
              |{ TEXT-002 } { lv_inserted }| ).

          ELSEIF lv_subrc = 4.

            zcl_cs02_logger=>log_info(
              |{ TEXT-002 } { lv_inserted }| ).

            zcl_cs02_logger=>log_warning(
              |{ TEXT-003 } { lv_duplicates }| ).

          ENDIF.

        CATCH cx_sy_open_sql_db INTO DATA(lx_error).

          " Datenbankfehler protokollieren
          zcl_cs02_logger=>log_error(
            lx_error->get_text( ) ).

      ENDTRY.

    ENDIF.

  ENDMETHOD.

ENDCLASS.
