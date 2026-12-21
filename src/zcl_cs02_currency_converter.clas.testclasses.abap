CLASS ltc_converter DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES lty_amount TYPE zcs02_customers-sales_volume_target.
    CLASS-DATA go_env TYPE REF TO if_osql_test_environment.

    CLASS-METHODS:
      class_setup,
      class_teardown.

    METHODS:
      setup,
      same_currency_unchanged FOR TESTING RAISING zcx_cs02_currency,
      direct_rate             FOR TESTING RAISING zcx_cs02_currency,
      newest_rate_is_used     FOR TESTING RAISING zcx_cs02_currency,
      reverse_rate            FOR TESTING RAISING zcx_cs02_currency,
      cross_rate_via_euro     FOR TESTING RAISING zcx_cs02_currency,
      factor_rate             FOR TESTING RAISING zcx_cs02_currency,
      missing_rate_raises     FOR TESTING.

ENDCLASS.

CLASS ltc_converter IMPLEMENTATION.

  METHOD class_setup.
    go_env = cl_osql_test_environment=>create(
               i_dependency_list = VALUE #( ( 'ZCS02_EXCH_RATE' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    go_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    DATA lt_rates TYPE STANDARD TABLE OF zcs02_exch_rate WITH EMPTY KEY.

    go_env->clear_doubles( ).

    lt_rates = VALUE #(
      ( kurst = 'EURX' fcurr = 'EUR' tcurr = 'USD' gdatu = '20260101' ukurs = '1.08'  ffact = 1   tfact = 1 )
      ( kurst = 'EURX' fcurr = 'EUR' tcurr = 'USD' gdatu = '20261201' ukurs = '1.05'  ffact = 1   tfact = 1 )
      ( kurst = 'EURX' fcurr = 'EUR' tcurr = 'GBP' gdatu = '20260101' ukurs = '0.85'  ffact = 1   tfact = 1 )
      ( kurst = 'EURX' fcurr = 'JPY' tcurr = 'EUR' gdatu = '20260101' ukurs = '0.625' ffact = 100 tfact = 1 ) ).

    go_env->insert_test_data( lt_rates ).
  ENDMETHOD.

  METHOD same_currency_unchanged.
    DATA(lv_act) = zcl_cs02_currency_converter=>convert(
                     im_v_amount = 500  im_v_from = 'EUR'
                     im_v_to     = 'EUR' im_v_date = '20260615' ).
    cl_abap_unit_assert=>assert_equals( act = lv_act exp = CONV lty_amount( 500 ) ).
  ENDMETHOD.

  METHOD direct_rate.
    DATA(lv_act) = zcl_cs02_currency_converter=>convert(
                     im_v_amount = 1000  im_v_from = 'EUR'
                     im_v_to     = 'USD' im_v_date = '20260615' ).
    cl_abap_unit_assert=>assert_equals( act = lv_act exp = CONV lty_amount( 1080 ) ).
  ENDMETHOD.

  METHOD newest_rate_is_used.
    DATA(lv_act) = zcl_cs02_currency_converter=>convert(
                     im_v_amount = 1000  im_v_from = 'EUR'
                     im_v_to     = 'USD' im_v_date = '20261216' ).
    cl_abap_unit_assert=>assert_equals( act = lv_act exp = CONV lty_amount( 1050 ) ).
  ENDMETHOD.

  METHOD reverse_rate.
    DATA(lv_act) = zcl_cs02_currency_converter=>convert(
                     im_v_amount = 850   im_v_from = 'GBP'
                     im_v_to     = 'EUR' im_v_date = '20260615' ).
    cl_abap_unit_assert=>assert_equals( act = lv_act exp = CONV lty_amount( 1000 ) ).
  ENDMETHOD.

  METHOD cross_rate_via_euro.
    DATA(lv_act) = zcl_cs02_currency_converter=>convert(
                     im_v_amount = 1050  im_v_from = 'USD'
                     im_v_to     = 'GBP' im_v_date = '20261216' ).
    cl_abap_unit_assert=>assert_equals( act = lv_act exp = CONV lty_amount( 850 ) ).
  ENDMETHOD.

  METHOD factor_rate.
    DATA(lv_act) = zcl_cs02_currency_converter=>convert(
                     im_v_amount = 10000 im_v_from = 'JPY'
                     im_v_to     = 'EUR' im_v_date = '20260615' ).
    cl_abap_unit_assert=>assert_equals( act = lv_act exp = CONV lty_amount( '62.50' ) ).
  ENDMETHOD.

  METHOD missing_rate_raises.
    TRY.
        zcl_cs02_currency_converter=>convert(
          im_v_amount = 1000  im_v_from = 'EUR'
          im_v_to     = 'USD' im_v_date = '20250101' ).
        cl_abap_unit_assert=>fail( msg = 'Exception erwartet' ).
      CATCH zcx_cs02_currency.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
