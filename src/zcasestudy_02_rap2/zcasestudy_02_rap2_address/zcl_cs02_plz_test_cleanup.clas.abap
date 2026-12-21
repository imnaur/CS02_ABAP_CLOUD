CLASS zcl_cs02_plz_test_cleanup DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

ENDCLASS.


CLASS zcl_cs02_plz_test_cleanup IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    " Adressen prüfen
    SELECT COUNT( * )
      FROM zcs02_address
      WHERE country  = 'DE'
        AND postcode = '80331'
        AND ( city = 'Bad Oeynhausen'
           OR city = 'Bielefeld' )
      INTO @DATA(lv_addresses).

    IF lv_addresses > 0.
      out->write( 'Ungültige Adressen noch vorhanden.' ).
      RETURN.
    ENDIF.

    " PLZ-Einträge prüfen
    SELECT COUNT( * )
      FROM zcs02_postcode
      WHERE country  = 'DE'
        AND postcode = '80331'
        AND ( city = 'Bad Oeynhausen'
           OR city = 'Bielefeld' )
      INTO @DATA(lv_count).

    IF lv_count <> 2.
      out->write( |Anzahl unerwartet: { lv_count }| ).
      RETURN.
    ENDIF.

    " Falsche Kombinationen löschen
    DELETE FROM zcs02_postcode
      WHERE country  = 'DE'
        AND postcode = '80331'
        AND ( city = 'Bad Oeynhausen'
           OR city = 'Bielefeld' ).

    DATA(lv_deleted) = sy-dbcnt.

    IF lv_deleted <> 2.
      ROLLBACK WORK.
      RETURN.
    ENDIF.

    COMMIT WORK.

    out->write( |Gelöschte PLZ-Einträge: { lv_deleted }| ).

  ENDMETHOD.

ENDCLASS.
