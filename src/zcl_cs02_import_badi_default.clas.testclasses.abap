CLASS ltcl_badi_default DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.

    CLASS-DATA sa_o_env TYPE REF TO if_osql_test_environment.
    CLASS-METHODS: class_setup, class_teardown.
    METHODS:
      setup,
      logs_count        FOR TESTING,
      logs_zero_errors  FOR TESTING.

ENDCLASS.


CLASS ltcl_badi_default IMPLEMENTATION.


  METHOD class_setup.

    sa_o_env = cl_osql_test_environment=>create( VALUE #( ( 'ZCS02_LOG' ) )  ).

  ENDMETHOD.

  METHOD class_teardown.

    sa_o_env->destroy(  ).

  ENDMETHOD.


  METHOD setup.

    sa_o_env->clear_doubles(  ).

  ENDMETHOD.

  METHOD logs_count.
    DATA(lo_cut) = NEW zcl_cs02_import_badi_default(  ).

    lo_cut->zif_cs02_import_badi~after_import(
      im_v_new_addresses = 5
      im_v_duplicates    = 2
      im_t_error_ids     = VALUE #(
      (  )
      (  ) )
                                             ).

    SELECT SINGLE log_comment FROM zcs02_log INTO @DATA(lv_comment).

    cl_abap_unit_assert=>assert_equals(
      EXPORTING
        act                  = lv_comment
        exp                  = |BAdI after_import: 5 neue Adressen, | &&
                                  |2 Duplikate, 2 Fehlerzeilen|
    ).

  ENDMETHOD.

  METHOD logs_zero_errors.

    DATA(lo_cut) = NEW zcl_cs02_import_badi_default(  ).

    lo_cut->zif_cs02_import_badi~after_import(
    im_v_new_addresses = 0
    im_v_duplicates    = 0
    im_t_error_ids     = VALUE #( )
                                             ).

    SELECT SINGLE log_comment FROM zcs02_log INTO @DATA(lv_comment).

    cl_abap_unit_assert=>assert_char_cp(
      EXPORTING
        act              = lv_comment
        exp              = '*0 Fehlerzeilen*'
                                       ).

  ENDMETHOD.


ENDCLASS.
