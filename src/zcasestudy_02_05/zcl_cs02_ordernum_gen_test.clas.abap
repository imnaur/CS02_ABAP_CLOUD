CLASS zcl_cs02_ordernum_gen_test DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.



    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_cs02_ordernum_gen_test IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    TRY.
        DATA(gv_first_order_number) = zcl_cs02_number_generator=>get_order_number(  ).
        out->write( |The order number:{ gv_first_order_number }| ).
      CATCH cx_number_ranges INTO DATA(lx1_error).
        out->write( lx1_error->get_text(  ) ).
    ENDTRY.
    TRY.
        DATA(gv_second_order_number) = zcl_cs02_number_generator=>get_order_number(  ).
        out->write( |The order number:{ gv_second_order_number }| ).
      CATCH cx_number_ranges INTO DATA(lx2_error).
        out->write( lx2_error->get_text(  ) ).
    ENDTRY.





  ENDMETHOD.
ENDCLASS.

*True testing is in test class...
