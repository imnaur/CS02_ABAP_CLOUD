CLASS ltcl_generator_customer DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.

    METHODS test_customer_format FOR TESTING.

ENDCLASS.


CLASS ltcl_generator_customer IMPLEMENTATION.

  METHOD test_customer_format.

*   Einstellige Nummer prüfen.
    cl_abap_unit_assert=>assert_equals(
      act = zcl_cs02_number_generator=>format_customer_number( '1' )
      exp = '000001'
    ).

*   Dreistellige Nummer prüfen.
    cl_abap_unit_assert=>assert_equals(
      act = zcl_cs02_number_generator=>format_customer_number( '123' )
      exp = '000123'
    ).

*   Fünfstellige Nummer prüfen.
    cl_abap_unit_assert=>assert_equals(
      act = zcl_cs02_number_generator=>format_customer_number( '12345' )
      exp = '012345'
    ).

*   Sechsstellige Nummer prüfen.
    cl_abap_unit_assert=>assert_equals(
      act = zcl_cs02_number_generator=>format_customer_number( '999999' )
      exp = '999999'
    ).

  ENDMETHOD.

ENDCLASS.
