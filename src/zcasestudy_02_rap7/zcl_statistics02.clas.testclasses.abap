CLASS ltc_statistics DEFINITION FINAL FOR TESTING
  DURATION SHORT RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    CONSTANTS gc_key_date TYPE d VALUE '20231024'.

    CLASS-DATA go_env TYPE REF TO if_osql_test_environment.
    DATA mo_cut TYPE REF TO zif_statistics02.

    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.

    METHODS average_sales_t191    FOR TESTING.
    METHODS max_sales_t191        FOR TESTING.
    METHODS day_sales_t191        FOR TESTING.
    METHODS fiscal_year_april     FOR TESTING.

ENDCLASS.

CLASS ltc_statistics IMPLEMENTATION.

  METHOD class_setup.

    go_env = cl_osql_test_environment=>create(
               i_dependency_list = VALUE #( ( 'ZCS02_CUSTORDERS' ) ( 'ZCS02_SETTINGS' ) ) ).

  ENDMETHOD.

  METHOD class_teardown.

    go_env->destroy( ).

  ENDMETHOD.

  METHOD setup.

    go_env->clear_doubles( ).
    mo_cut = NEW zcl_statistics02( ).

    " Bestellungen aus T191
    DATA lt_orders TYPE STANDARD TABLE OF zcs02_custorders WITH EMPTY KEY.
    lt_orders = VALUE #( currency = 'EUR' status = 'BA'
      ( order_id = '000001' customer_id = '000001' order_date = '20221220' order_total = 15000 )
      ( order_id = '000002' customer_id = '000001' order_date = '20230115' order_total = 1000 )
      ( order_id = '000003' customer_id = '000001' order_date = '20230116' order_total = 2000 )
      ( order_id = '000004' customer_id = '000002' order_date = '20230117' order_total = 30000 )
      ( order_id = '000005' customer_id = '000001' order_date = '20230118' order_total = 4000 )
      ( order_id = '000006' customer_id = '000001' order_date = '20230119' order_total = 8000 )
      ( order_id = '000007' customer_id = '000001' order_date = '20230120' order_total = 9000 )
      ( order_id = '000008' customer_id = '000003' order_date = '20230121' order_total = 2000 )
      ( order_id = '000009' customer_id = '000004' order_date = '20230522' order_total = 4000 )
      ( order_id = '000010' customer_id = '000001' order_date = '20231024' order_total = 5000 ) ).
    go_env->insert_test_data( lt_orders ).

  ENDMETHOD.

  METHOD average_sales_t191.

    " (1000 + 2000 + 4000 + 8000 + 9000 + 5000) / 6
    cl_abap_unit_assert=>assert_equals(
      exp = CONV zif_statistics02=>ty_amount( '4833.33' )
      act = mo_cut->average_sales( im_v_customer_id = '000001'
                                   im_v_key_date    = gc_key_date ) ).

  ENDMETHOD.

  METHOD max_sales_t191.

    cl_abap_unit_assert=>assert_equals(
      exp = CONV zif_statistics02=>ty_amount( '15000' )
      act = mo_cut->max_sales( '000001' ) ).

  ENDMETHOD.

  METHOD day_sales_t191.

    cl_abap_unit_assert=>assert_equals(
      exp = CONV zif_statistics02=>ty_amount( '218.86' )
      act = mo_cut->day_sales( gc_key_date ) ).

  ENDMETHOD.

  METHOD fiscal_year_april.

    " Geschäftsjahr 01.04.2023 bis 31.03.2024
    DATA lt_settings TYPE STANDARD TABLE OF zcs02_settings WITH EMPTY KEY.
    lt_settings = VALUE #( ( settings_id = '1' fy_start_month = '04' ) ).
    go_env->insert_test_data( lt_settings ).

    " Nur die Bestellung vom 24.10.2023 liegt im GJ
    cl_abap_unit_assert=>assert_equals(
      exp = CONV zif_statistics02=>ty_amount( '5000' )
      act = mo_cut->average_sales( im_v_customer_id = '000001'
                                   im_v_key_date    = gc_key_date ) ).

    " (4000 + 5000) / 207 Tage (01.04. bis 24.10.)
    cl_abap_unit_assert=>assert_equals(
      exp = CONV zif_statistics02=>ty_amount( '43.48' )
      act = mo_cut->day_sales( gc_key_date ) ).

  ENDMETHOD.

ENDCLASS.
