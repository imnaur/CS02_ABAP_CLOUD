CLASS zcl_cs02_order_numrange_setup DEFINITION PUBLIC FINAL CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .

ENDCLASS.

CLASS zcl_cs02_order_numrange_setup IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    TRY.
        cl_numberrange_intervals=>create(
          EXPORTING
            object    = 'ZCS02_ORD'
                      interval  = VALUE #(
                      (  nrrangenr = '01'
                        fromnumber = '000001'
                        tonumber = '099999' )
                       )

        IMPORTING
          error     = DATA(lv_error)
        ).
        out->write( COND string(
                                WHEN lv_error IS INITIAL
                                THEN 'Interval created successfully.'
                                ELSE 'Something went wrong.' ) ).
      CATCH cx_number_ranges INTO DATA(lx_error).
        out->write( lx_error->get_text(  ) ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
