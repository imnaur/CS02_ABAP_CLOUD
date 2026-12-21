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
      IMPORTING im_t_postcodes TYPE gty_t_postcodes
      RAISING   cx_sy_open_sql_db.

ENDCLASS.


CLASS zcl_cs02_postcode_fill IMPLEMENTATION.

  METHOD save_postcodes.

    " Leere Tabelle überspringen
    CHECK im_t_postcodes IS NOT INITIAL.

    " Neue PLZ-Daten speichern
    INSERT zcs02_postcode FROM TABLE @im_t_postcodes
      ACCEPTING DUPLICATE KEYS.

    " Ergebnis sichern
    DATA(lv_subrc) = sy-subrc.
    DATA(lv_inserted) = sy-dbcnt.

    DATA(lv_duplicates) = lines( im_t_postcodes )
                          - lv_inserted.

    " Gespeicherte Einträge protokollieren
    zcl_cs02_logger=>log_info(
      |{ TEXT-002 } { lv_inserted }| ).

    " Duplikate protokollieren
    IF lv_subrc = 4.

      zcl_cs02_logger=>log_warning(
        |{ TEXT-003 } { lv_duplicates }| ).

    ENDIF.

  ENDMETHOD.

ENDCLASS.
