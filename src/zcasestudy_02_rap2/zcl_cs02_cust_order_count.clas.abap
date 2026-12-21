CLASS zcl_cs02_cust_order_count DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.

ENDCLASS.

CLASS zcl_cs02_cust_order_count IMPLEMENTATION.

  METHOD if_sadl_exit_calc_element_read~get_calculation_info.

    IF line_exists( it_requested_calc_elements[ table_line = 'ORDERCOUNT' ] ).
      INSERT CONV #( 'CUSTOMERID' ) INTO TABLE et_requested_orig_elements.
    ENDIF.

  ENDMETHOD.

  METHOD if_sadl_exit_calc_element_read~calculate.

    TYPES: BEGIN OF lty_customer,
             customerid TYPE zcst2_customer_id,
             ordercount TYPE i,
           END OF lty_customer.
    DATA lt_customers TYPE STANDARD TABLE OF lty_customer WITH EMPTY KEY.
    DATA lt_range     TYPE RANGE OF zcst2_customer_id.

    MOVE-CORRESPONDING it_original_data TO lt_customers.
    IF lt_customers IS INITIAL.
      RETURN.
    ENDIF.

    lt_range = VALUE #( FOR ls_c IN lt_customers
                        ( sign = 'I' option = 'EQ' low = ls_c-customerid ) ).

    SELECT customer_id, COUNT( * ) AS order_count
      FROM zcs02_custorders
      WHERE customer_id IN @lt_range
      GROUP BY customer_id
      INTO TABLE @DATA(lt_counts).

    LOOP AT lt_customers ASSIGNING FIELD-SYMBOL(<ls_customer>).

      <ls_customer>-ordercount = VALUE #( lt_counts[ customer_id = <ls_customer>-customerid ]-order_count OPTIONAL ).

    ENDLOOP.

    MOVE-CORRESPONDING lt_customers TO ct_calculated_data.

  ENDMETHOD.

ENDCLASS.
