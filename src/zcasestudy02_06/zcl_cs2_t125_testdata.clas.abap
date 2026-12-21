CLASS zcl_cs2_t125_testdata DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs2_t125_testdata IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lt_orders TYPE STANDARD TABLE OF zcs02_custorders WITH EMPTY KEY.
    DATA lt_items  TYPE STANDARD TABLE OF zcs02_orderitems WITH EMPTY KEY.
    DATA lv_ts     TYPE timestampl.

    GET TIME STAMP FIELD lv_ts.
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    lt_orders = VALUE #( info = 'T125 Test Order'
                         created_by = lv_user created_at = lv_ts
                         last_changed_by = lv_user last_changed_at = lv_ts
                         local_last_changed_at = lv_ts
      ( order_id = 'T12501' customer_id = '000001' order_date = '20261218'
        order_total = '450.00'  currency = 'EUR' status = 'BA' )
      ( order_id = 'T12502' customer_id = '000001' order_date = '20261219'
        order_total = '200.00'  currency = 'USD' status = 'BB' )
      ( order_id = 'T12503' customer_id = '000002' order_date = '20261219'
        order_total = '1200.00' currency = 'EUR' status = 'ST' )
      ( order_id = 'T12504' customer_id = '000003' order_date = '20261220'
        order_total = '75.50'   currency = 'EUR' status = 'BN' )
              ( order_id = 'T12505' customer_id = '000003' order_date = '20261221'
        order_total = '320.00'  currency = 'EUR' status = 'BA' discount = '10.00' ) ).

    lt_items = VALUE #( info = 'T125 Test Order' unit = 'ST'
                        created_by = lv_user created_at = lv_ts
                        last_changed_by = lv_user last_changed_at = lv_ts
                        local_last_changed_at = lv_ts
      ( order_id = 'T12501' order_item = '001' customer_id = '000001'
        item_id = 'L000000001' item_description = 'Oil Change'
        quantity = 3 price = '50.00'  currency = 'EUR' item_total = '150.00' )
      ( order_id = 'T12501' order_item = '002' customer_id = '000001'
        item_id = 'L000000003' item_description = 'Brake Service'
        quantity = 3 price = '100.00' currency = 'EUR' item_total = '300.00' )
      ( order_id = 'T12502' order_item = '001' customer_id = '000001'
        item_id = 'L000000002' item_description = 'Vehicle Inspection'
        quantity = 2 price = '100.00' currency = 'USD' item_total = '200.00' )
      ( order_id = 'T12503' order_item = '001' customer_id = '000002'
        item_id = 'L000000003' item_description = 'Brake Service'
        quantity = 4 price = '300.00' currency = 'EUR' item_total = '1200.00' )
      ( order_id = 'T12504' order_item = '001' customer_id = '000003'
        item_id = 'L000000001' item_description = 'Oil Change'
        quantity = 1 price = '75.50'  currency = 'EUR' item_total = '75.50' ) ).

    MODIFY zcs02_custorders FROM TABLE @lt_orders.
    out->write( |Bestellungen: { sy-dbcnt }| ).
    MODIFY zcs02_orderitems FROM TABLE @lt_items.
    out->write( |Positionen: { sy-dbcnt }| ).
  ENDMETHOD.
ENDCLASS.
