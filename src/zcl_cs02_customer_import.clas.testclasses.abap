CLASS ltcl_import_settings DEFINITION DEFERRED.
CLASS zcl_cs02_customer_import DEFINITION LOCAL FRIENDS ltcl_import_settings.

CLASS ltcl_import_settings DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA ia_o_cut TYPE REF TO zcl_cs02_customer_import.
    CLASS-DATA sa_o_env TYPE REF TO if_osql_test_environment.
    CLASS-METHODS: class_setup, class_teardown.

    METHODS:
      setup,
      prepare_settings IMPORTING
                         im_v_active TYPE abap_boolean
                         im_v_regex  TYPE string OPTIONAL,
      is_accepted IMPORTING
                            im_v_email           TYPE string
                  RETURNING VALUE(re_v_accepted) TYPE abap_boolean,

      check_disabled        FOR TESTING
        RAISING
          zcx_cs02_import,
      custom_regex_rejects  FOR TESTING,
      invalid_regex_rejects FOR TESTING.

ENDCLASS.


CLASS ltcl_import_settings IMPLEMENTATION.

  METHOD class_setup.

    sa_o_env = cl_osql_test_environment=>create( VALUE #( ( 'ZCS02_SETTINGS' ) ) ).

  ENDMETHOD.

  METHOD class_teardown.

    sa_o_env->destroy(  ).

  ENDMETHOD.


  METHOD setup.

    sa_o_env->clear_doubles(  ).
    ia_o_cut = NEW #(  ).


  ENDMETHOD.


  METHOD is_accepted.

    DATA(ls_row) = VALUE zcl_cs02_customer_import=>gty_s_import( contact_type = 'E' value1 = im_v_email ).

    TRY.
        ia_o_cut->check_email(
          CHANGING  ch_s_row = ls_row ).
        re_v_accepted = abap_true.
      CATCH zcx_cs02_import.
        re_v_accepted = abap_false.

    ENDTRY.


  ENDMETHOD.

  METHOD prepare_settings.

    DATA lt_settings TYPE STANDARD TABLE OF zcs02_settings WITH EMPTY KEY.
    lt_settings = VALUE #(
                       ( email_check_active = im_v_active email_regex = im_v_regex ) ).

    sa_o_env->insert_test_data( lt_settings ).
    ia_o_cut->load_settings(  ).

  ENDMETHOD.


  METHOD custom_regex_rejects.

    prepare_settings( im_v_active = abap_true im_v_regex = '^[a-z]+@firma\.de$' ).

    cl_abap_unit_assert=>assert_false( is_accepted( im_v_email = 'max@example.com' ) ).



  ENDMETHOD.

  METHOD invalid_regex_rejects.

    prepare_settings( im_v_active = abap_true im_v_regex = '[]' ).

    cl_abap_unit_assert=>assert_false( is_accepted( im_v_email = 'max@example.com' ) ).


  ENDMETHOD.


  METHOD check_disabled.

    prepare_settings( im_v_active = abap_false ).
    cl_abap_unit_assert=>assert_true( is_accepted( 'no-mail' ) ).

  ENDMETHOD.


ENDCLASS.
