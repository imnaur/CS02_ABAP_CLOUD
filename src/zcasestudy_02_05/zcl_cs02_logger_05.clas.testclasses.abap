CLASS ltcl_logger DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    CLASS-DATA go_env TYPE REF TO if_osql_test_environment.
    CLASS-METHODS: class_setup, class_teardown.
    METHODS:
      setup,
      saves_exception FOR TESTING,
      ignores_empty   FOR TESTING.
ENDCLASS.


CLASS ltcl_logger IMPLEMENTATION.



  METHOD class_setup.
    go_env = cl_osql_test_environment=>create(
     VALUE #( (  'ZCS02_LOG' ) )
     ).
  ENDMETHOD.

  METHOD class_teardown.
    go_env->destroy(  ).
  ENDMETHOD.

  METHOD ignores_empty.

    DATA lx_empty TYPE REF TO cx_root.
    cl_abap_unit_assert=>assert_false( zcl_cs02_logger_05=>save_logg( lx_empty ) ).

  ENDMETHOD.

  METHOD saves_exception.

    DATA(lx_error) = NEW cx_sy_zerodivide(  ).

    cl_abap_unit_assert=>assert_true( zcl_cs02_logger_05=>save_logg( lx_error )  ).

    SELECT *
    FROM zcs02_log
    INTO TABLE @DATA(lt_logg).

    cl_abap_unit_assert=>assert_equals(
      EXPORTING
        act                  = lines( lt_logg )
        exp                  = 1

    ).

  ENDMETHOD.

  METHOD setup.

    go_env->clear_doubles(  ).

  ENDMETHOD.

ENDCLASS.
