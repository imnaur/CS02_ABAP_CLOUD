CLASS zcl_statistics02 DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_statistics02.

  PRIVATE SECTION.
    CONSTANTS gc_status_cancelled TYPE zcst2_status VALUE zif_cs02_constants=>gc_order_status-cancelled .

    METHODS:
      get_key_date
        IMPORTING im_v_key_date    TYPE d
        RETURNING VALUE(re_v_date) TYPE d,

      get_fy_start
        IMPORTING im_v_key_date     TYPE d
        RETURNING VALUE(re_v_start) TYPE d,

      net_amount
        IMPORTING im_v_total         TYPE zcst2_order_total
                  im_v_discount      TYPE zcst2_discount
        RETURNING VALUE(re_v_amount) TYPE zif_statistics02=>ty_amount.

ENDCLASS.

CLASS zcl_statistics02 IMPLEMENTATION.

  METHOD zif_statistics02~average_sales.

    DATA(lv_key_date) = get_key_date( im_v_key_date ).
    DATA(lv_fy_start) = get_fy_start( lv_key_date ).

    SELECT order_total, discount
      FROM zcs02_custorders
      WHERE customer_id = @im_v_customer_id
        AND order_date BETWEEN @lv_fy_start AND @lv_key_date
        AND status <> @gc_status_cancelled
      INTO TABLE @DATA(lt_orders).

    IF lt_orders IS INITIAL.
      RETURN.
    ENDIF.

    DATA(lv_sum) = REDUCE zif_statistics02=>ty_amount(
                 INIT s TYPE zif_statistics02=>ty_amount
                 FOR ls_order IN lt_orders
                 NEXT s = s + net_amount( im_v_total    = ls_order-order_total
                                          im_v_discount = ls_order-discount ) ).
    re_v_amount = lv_sum / lines( lt_orders ).

  ENDMETHOD.

  METHOD zif_statistics02~max_sales.

    SELECT
        SINGLE FROM zcs02_custorders
        FIELDS MAX( division( CAST( order_total AS DEC( 15, 2 ) ) * ( 100 - discount ), 100, 2 ) )
        WHERE customer_id = @im_v_customer_id AND status <> @gc_status_cancelled
        INTO @re_v_amount.

  ENDMETHOD.

  METHOD zif_statistics02~day_sales.

    DATA(lv_key_date) = get_key_date( im_v_key_date ).
    DATA(lv_fy_start) = get_fy_start( lv_key_date ).

    SELECT order_total, discount
      FROM zcs02_custorders
      WHERE order_date BETWEEN @lv_fy_start AND @lv_key_date
        AND status <> @gc_status_cancelled
      INTO TABLE @DATA(lt_orders).

    DATA(lv_sum) = REDUCE zif_statistics02=>ty_amount(
                 INIT s TYPE zif_statistics02=>ty_amount
                 FOR ls_order IN lt_orders
                 NEXT s = s + net_amount( im_v_total    = ls_order-order_total
                                          im_v_discount = ls_order-discount ) ).

    DATA(lv_days) = lv_key_date - lv_fy_start + 1.
    re_v_amount = lv_sum / lv_days.

  ENDMETHOD.

  METHOD get_key_date.

    re_v_date = COND #( WHEN im_v_key_date IS INITIAL
                        THEN cl_abap_context_info=>get_system_date( )
                        ELSE im_v_key_date ).

  ENDMETHOD.

  METHOD get_fy_start.

    DATA lv_month TYPE n LENGTH 2 VALUE '01'.
    DATA lv_day TYPE n LENGTH 2 VALUE '01'.

    SELECT SINGLE fy_start_month
           FROM zcs02_settings
           INTO @DATA(lv_setting).
    IF sy-subrc = 0 AND lv_setting BETWEEN 1 AND 12.
      lv_month = lv_setting.
    ENDIF.

    DATA(lv_year) = CONV i( im_v_key_date(4) ).
    IF im_v_key_date+4(2) < lv_month.
      lv_year = lv_year - 1.
    ENDIF.

    re_v_start = |{ lv_year }{ lv_month }{ lv_day }|.

  ENDMETHOD.

  METHOD net_amount.

    re_v_amount = im_v_total * ( 100 - im_v_discount ) / 100.

  ENDMETHOD.

ENDCLASS.
