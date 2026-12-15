*"* use this source file for your ABAP unit test classes

" Testklasse definieren
CLASS ltcl_postcode_fill DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.

    " SQL-Testumgebung
    CLASS-DATA sa_o_env TYPE REF TO if_osql_test_environment.

    CLASS-METHODS:
      class_setup,
      class_teardown.

    METHODS:
      setup,

      " PLZ-Daten prüfen
      saves_new_postcodes       FOR TESTING,
      skips_duplicate_postcodes FOR TESTING,
      saves_multiple_cities     FOR TESTING,
      saves_different_countries FOR TESTING,
      handles_empty_table       FOR TESTING.

ENDCLASS.


CLASS ltcl_postcode_fill IMPLEMENTATION.

  METHOD class_setup.

    " Testtabellen erstellen
    sa_o_env = cl_osql_test_environment=>create(
      VALUE #(
        ( 'ZCS02_POSTCODE' )
        ( 'ZCS02_LOG' )
      )
    ).

  ENDMETHOD.


  METHOD class_teardown.

    " Testumgebung entfernen
    sa_o_env->destroy( ).

  ENDMETHOD.


  METHOD setup.

    " Testtabellen leeren
    sa_o_env->clear_doubles( ).

  ENDMETHOD.


  METHOD saves_new_postcodes.

    DATA lt_postcodes
      TYPE zcl_cs02_postcode_fill=>gty_t_postcodes.

    " Testdaten vorbereiten
    lt_postcodes = VALUE #(
      ( client   = sy-mandt
        country  = 'DE'
        postcode = '22159'
        city     = 'Hamburg' )
    ).

    " PLZ-Daten speichern
    zcl_cs02_postcode_fill=>save_postcodes(
      im_t_postcodes = lt_postcodes ).

    " Gespeicherte Daten lesen
    SELECT *
      FROM zcs02_postcode
      WHERE country  = 'DE'
        AND postcode = '22159'
      INTO TABLE @DATA(lt_saved).

    " Anzahl prüfen
    cl_abap_unit_assert=>assert_equals(
      act = lines( lt_saved )
      exp = 1 ).

    " Land prüfen
    cl_abap_unit_assert=>assert_equals(
      act = lt_saved[ 1 ]-country
      exp = 'DE' ).

    " PLZ prüfen
    cl_abap_unit_assert=>assert_equals(
      act = lt_saved[ 1 ]-postcode
      exp = '22159' ).

    " Ort prüfen
    cl_abap_unit_assert=>assert_equals(
      act = lt_saved[ 1 ]-city
      exp = 'Hamburg' ).

  ENDMETHOD.


  METHOD skips_duplicate_postcodes.

    DATA lt_postcodes
      TYPE zcl_cs02_postcode_fill=>gty_t_postcodes.

    " Testdaten vorbereiten
    lt_postcodes = VALUE #(
      ( client   = sy-mandt
        country  = 'DE'
        postcode = '22159'
        city     = 'Hamburg' )
    ).

    " Erster Speichervorgang
    zcl_cs02_postcode_fill=>save_postcodes(
      im_t_postcodes = lt_postcodes ).

    " Zweiter Speichervorgang
    zcl_cs02_postcode_fill=>save_postcodes(
      im_t_postcodes = lt_postcodes ).

    " Gespeicherte Einträge zählen
    SELECT COUNT( * )
      FROM zcs02_postcode
      WHERE country  = 'DE'
        AND postcode = '22159'
        AND city     = 'Hamburg'
      INTO @DATA(lv_count).

    " Duplikate prüfen
    cl_abap_unit_assert=>assert_equals(
      act = lv_count
      exp = 1 ).

  ENDMETHOD.


  METHOD saves_multiple_cities.

    DATA lt_postcodes
      TYPE zcl_cs02_postcode_fill=>gty_t_postcodes.

    " Gleiche PLZ, verschiedene Orte
    lt_postcodes = VALUE #(
      ( client   = sy-mandt
        country  = 'DE'
        postcode = '12345'
        city     = 'Testort A' )

      ( client   = sy-mandt
        country  = 'DE'
        postcode = '12345'
        city     = 'Testort B' )
    ).

    " PLZ-Daten speichern
    zcl_cs02_postcode_fill=>save_postcodes(
      im_t_postcodes = lt_postcodes ).

    " Orte zählen
    SELECT COUNT( * )
      FROM zcs02_postcode
      WHERE country  = 'DE'
        AND postcode = '12345'
      INTO @DATA(lv_count).

    " Beide Orte prüfen
    cl_abap_unit_assert=>assert_equals(
      act = lv_count
      exp = 2 ).

  ENDMETHOD.


  METHOD saves_different_countries.

    DATA lt_postcodes
      TYPE zcl_cs02_postcode_fill=>gty_t_postcodes.

    " Gleiche PLZ, verschiedene Länder
    lt_postcodes = VALUE #(
      ( client   = sy-mandt
        country  = 'DE'
        postcode = '1234'
        city     = 'Testort' )

      ( client   = sy-mandt
        country  = 'AT'
        postcode = '1234'
        city     = 'Testort' )
    ).

    " PLZ-Daten speichern
    zcl_cs02_postcode_fill=>save_postcodes(
      im_t_postcodes = lt_postcodes ).

    " Einträge zählen
    SELECT COUNT( * )
      FROM zcs02_postcode
      WHERE postcode = '1234'
        AND city     = 'Testort'
      INTO @DATA(lv_count).

    " Beide Länder prüfen
    cl_abap_unit_assert=>assert_equals(
      act = lv_count
      exp = 2 ).

  ENDMETHOD.


  METHOD handles_empty_table.

    DATA lt_postcodes
      TYPE zcl_cs02_postcode_fill=>gty_t_postcodes.

    " Leere Tabelle übergeben
    zcl_cs02_postcode_fill=>save_postcodes(
      im_t_postcodes = lt_postcodes ).

    " Gesamten Testbestand prüfen
    SELECT COUNT( * )
      FROM zcs02_postcode
      INTO @DATA(lv_count).                       "#EC CI_NOWHERE

    " Keine Einträge erwartet
    cl_abap_unit_assert=>assert_equals(
      act = lv_count
      exp = 0 ).

  ENDMETHOD.

ENDCLASS.
