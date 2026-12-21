CLASS ltcl_mail_validation DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS:
      valid_standart        FOR TESTING,
      valid_with_dash       FOR TESTING,
      valid_with_dot        FOR TESTING,
      invalid_short_tld     FOR TESTING,
      invalid_without_at    FOR TESTING,
      invalid_illegal_char  FOR TESTING,
      invalid_dots_after_at FOR TESTING,
      invalid_long_tld      FOR TESTING.

ENDCLASS.


CLASS ltcl_mail_validation IMPLEMENTATION.

  METHOD valid_standart.

    cl_abap_unit_assert=>assert_true( zcl_cs02_validator=>is_valid_email( 'maxmustermann111@gmail.com' ) ).

  ENDMETHOD.


  METHOD valid_with_dash.

    cl_abap_unit_assert=>assert_true( zcl_cs02_validator=>is_valid_email( 'tanjamueller-hans@autohaus-hans.net' ) ).

  ENDMETHOD.


  METHOD valid_with_dot.

    cl_abap_unit_assert=>assert_true( zcl_cs02_validator=>is_valid_email( 'felix.fox@gmx.de' ) ).

  ENDMETHOD.


  METHOD invalid_illegal_char.

    cl_abap_unit_assert=>assert_false( zcl_cs02_validator=>is_valid_email( 'felix?fox@gmx.de'  ) ).

  ENDMETHOD.


  METHOD invalid_short_tld.

    cl_abap_unit_assert=>assert_false( zcl_cs02_validator=>is_valid_email( 'maxmustermann@gmail.c'  ) ).

  ENDMETHOD.


  METHOD invalid_without_at.

    cl_abap_unit_assert=>assert_false( zcl_cs02_validator=>is_valid_email( 'tanjamuellergmail.com'  ) ).

  ENDMETHOD.


  METHOD invalid_dots_after_at.

    cl_abap_unit_assert=>assert_false( zcl_cs02_validator=>is_valid_email( 'fraumusterfrau@gmail..com'  ) ).


  ENDMETHOD.


  METHOD invalid_long_tld.

    cl_abap_unit_assert=>assert_false( zcl_cs02_validator=>is_valid_email( 'tanjamuellergmail.dede'  ) ).


  ENDMETHOD.

ENDCLASS.

**********************************************************************

CLASS ltcl_validator_settings DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS:
      custom_regex_accepts   FOR TESTING,
      custom_regex_rejects   FOR TESTING,
      invalid_regex_is_false FOR TESTING.

ENDCLASS.


CLASS ltcl_validator_settings IMPLEMENTATION.


  METHOD custom_regex_accepts.

    cl_abap_unit_assert=>assert_true( zcl_cs02_validator=>is_valid_email(
                                        im_v_email = 'maxmustermann@firma.de'
                                        im_v_regex = '^[a-z]+@firma\.de$' ) ).

  ENDMETHOD.

  METHOD custom_regex_rejects.

* Mail address is correct, regex isn't
    cl_abap_unit_assert=>assert_false( zcl_cs02_validator=>is_valid_email(
                                        im_v_email = 'maxmustermann@icloud.com'
                                        im_v_regex = '^[a-z]+@firma\.de$'
                                      ) ).

  ENDMETHOD.

  METHOD invalid_regex_is_false.

    cl_abap_unit_assert=>assert_false( zcl_cs02_validator=>is_valid_email(
                                         im_v_email = 'maxmustermann@gmail.com'
                                         im_v_regex = '[]'
                                       ) ).

  ENDMETHOD.

ENDCLASS.

