*CLASS ltcl_logger DEFINITION FINAL FOR TESTING
*  DURATION SHORT
*  RISK LEVEL HARMLESS.
*
*  PRIVATE SECTION.
*    CLASS-DATA sa_o_env TYPE REF TO if_osql_test_environment.
*    CLASS-METHODS: class_setup, class_teardown.
*    METHODS:
*      setup,
*      saves_exception FOR TESTING,
*      saves_import_info for TESTING,
*      saves_warning for testing.
*ENDCLASS.
*
*
*CLASS ltcl_logger IMPLEMENTATION.
*
*  METHOD class_setup.
*    sa_o_env = cl_osql_test_environment=>create(
*     VALUE #( (  'ZCS02_LOG' ) )
*     ).
*  ENDMETHOD.
*
*
*  METHOD class_teardown.
*    sa_o_env->destroy(  ).
*  ENDMETHOD.
*
*
*
*
*  METHOD saves_exception.
*
*
*  ENDMETHOD.
*
*  METHOD setup.
*
*    sa_o_env->clear_doubles(  ).
*
*  ENDMETHOD.
*
*  METHOD saves_import_info.
*
*
*    zcl_cs02_logger=>write_log(
*      im_v_message = 'Import starts.'
*      im_v_type    = zcl_cs02_logger=>cv_info
*    ).
*
*    SELECT *
*    FROM zcs02_log
*    INTO TABLE @DATA(lt_logg).
*
*    cl_abap_unit_assert=>assert_equals(
*      EXPORTING
*        act                  = lines( lt_logg )
*        exp                  = 1
*        msg                  = 'Exactly one entry should be saved.'
*    ).
*
*
*  ENDMETHOD.
*
*  METHOD saves_warning.
*
*  ENDMETHOD.
*
*ENDCLASS.
