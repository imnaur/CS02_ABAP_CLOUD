CLASS zcl_cs02_number_generator DEFINITION PUBLIC FINAL CREATE PRIVATE.

  PUBLIC SECTION.

    CLASS-METHODS get_customer_number
      RETURNING VALUE(rv_customer_id)
                  TYPE zcst2_customer_id
      RAISING   cx_number_ranges.

    CLASS-METHODS get_order_number
      RETURNING VALUE(rv_order_id) TYPE zcst2_order_id
      RAISING   cx_number_ranges.

    CLASS-METHODS format_customer_number
      IMPORTING iv_number             TYPE string
      RETURNING VALUE(rv_customer_id)
                  TYPE zcst2_customer_id.

ENDCLASS.

CLASS zcl_cs02_number_generator IMPLEMENTATION.

  METHOD get_customer_number.

*   Neue Kundennummer anfordern.

    cl_numberrange_runtime=>number_get(
    EXPORTING
    object = 'ZCS02_CUST'
    nr_range_nr = '01'
    quantity = 1
    IMPORTING
    number = DATA(lv_number)
    ).

*   Kundennummer formatieren.
    rv_customer_id = format_customer_number(
      CONV string( lv_number )
    ).

  ENDMETHOD.

*************************************************

  METHOD get_order_number.

    DATA lv_order_number_5 TYPE n LENGTH 5.

    cl_numberrange_runtime=>number_get(
      EXPORTING
        nr_range_nr       = '01'
        object            = 'ZCS02_ORD'
        quantity = 1

      IMPORTING
        number            = DATA(lv_order_number)
    ).
    lv_order_number_5 = lv_order_number.
    rv_order_id = |B{ lv_order_number_5 }|.

  ENDMETHOD.

  METHOD format_customer_number.
*- Sechsstelligen Nummerntyp definieren.
    TYPES ty_customer_id TYPE n LENGTH 6.
*- Kundennummer formatieren.
    rv_customer_id = CONV ty_customer_id( iv_number ).
  ENDMETHOD.

ENDCLASS.
