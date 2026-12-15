CLASS zcl_cs02_number_generator_test DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .

ENDCLASS.



CLASS zcl_cs02_number_generator_test IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    TRY.
        DATA(lv_first_id) = zcl_cs02_number_generator=>get_customer_number( ).
        DATA(lv_second_id) = zcl_cs02_number_generator=>get_customer_number( ).

        out->write( |{ TEXT-001 } { lv_first_id }| ).
        out->write( |{ TEXT-004 } { lv_second_id }| ).

        IF strlen( lv_first_id ) = 6
           AND strlen( lv_second_id ) = 6
           AND lv_first_id CO '0123456789'
           AND lv_second_id CO '0123456789'
           AND CONV i( lv_second_id ) =
               CONV i( lv_first_id ) + 1.
          out->write( TEXT-005 ).
        ELSE.
          out->write( 'Test failed: Expected two six-digit customer IDs in ascending order.'(002) ).
        ENDIF.

      CATCH cx_number_ranges INTO DATA(lx_number_ranges).
        out->write( |{ TEXT-003 } { lx_number_ranges->get_text( ) }| ).
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
