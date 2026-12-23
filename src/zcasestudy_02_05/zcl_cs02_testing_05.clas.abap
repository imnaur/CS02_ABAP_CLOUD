CLASS zcl_cs02_testing_05 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_cs02_testing_05 IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

*    DELETE FROM zcs02_custorders WHERE customer_id = ''.
*    out->write( 'Successfully!' ).


    MODIFY zcs02_article FROM TABLE @( VALUE #(
      ( item_id = 'A0001' item_description = 'Test article 1' price = '10.00' currency = 'EUR' default_quantity = 1 unit = 'ST' )
      ( item_id = 'A0002' item_description = 'Test article 2' price = '25.50' currency = 'EUR' default_quantity = 1 unit = 'ST' ) ) ).
      out->write( 'Successfully!' ).

  ENDMETHOD.
ENDCLASS.
