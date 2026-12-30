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

    DELETE FROM zcs02_customers WHERE sales_volume > 0.
    out->write( 'Successfully!' ).

*
*    MODIFY zcs02_article FROM TABLE @( VALUE #(
*  ( item_id = 'A0001' item_description = 'Oil changing' price = '140.00' currency = 'EUR' default_quantity = 1 unit = 'EA' )
*  ( item_id = 'A0002' item_description = 'Engine oil' price = '25.50' currency = 'EUR' default_quantity = 1 unit = 'EA' )
*  ( item_id = 'A0003' item_description = 'Oil filter' price = '15.00' currency = 'EUR' default_quantity = 1 unit = 'EA' )
*  ( item_id = 'A0004' item_description = 'Air filter' price = '22.90' currency = 'EUR' default_quantity = 1 unit = 'EA' )
*  ( item_id = 'A0005' item_description = 'Brake pads' price = '85.00' currency = 'EUR' default_quantity = 1 unit = 'EA' )
*  ( item_id = 'A0006' item_description = 'Brake discs' price = '120.00' currency = 'EUR' default_quantity = 2 unit = 'EA' )
*  ( item_id = 'A0007' item_description = 'Car battery' price = '160.00' currency = 'EUR' default_quantity = 1 unit = 'EA' )
*  ( item_id = 'A0008' item_description = 'Winter tires' price = '95.00' currency = 'EUR' default_quantity = 4 unit = 'EA' )
*  ( item_id = 'A0009' item_description = 'Summer tires' price = '110.00' currency = 'EUR' default_quantity = 4 unit = 'EA' )
*  ( item_id = 'A0010' item_description = 'Wheel alignment' price = '75.00' currency = 'EUR' default_quantity = 1 unit = 'EA' )
*  ( item_id = 'A0011' item_description = 'Car wash' price = '18.50' currency = 'EUR' default_quantity = 1 unit = 'EA' )
*  ( item_id = 'A0012' item_description = 'Interior cleaning' price = '65.00' currency = 'EUR' default_quantity = 1 unit = 'EA' )
*  ( item_id = 'A0013' item_description = 'Engine repair' price = '450.00' currency = 'EUR' default_quantity = 1 unit = 'EA' )
*  ( item_id = 'A0014' item_description = 'Transmission oil' price = '55.00' currency = 'EUR' default_quantity = 1 unit = 'EA' )
*  ( item_id = 'A0015' item_description = 'Spark plugs' price = '12.00' currency = 'EUR' default_quantity = 4 unit = 'EA' )
*  ( item_id = 'A0016' item_description = 'Windshield wipers' price = '29.90' currency = 'EUR' default_quantity = 1 unit = 'EA' )
*  ( item_id = 'A0017' item_description = 'Coolant' price = '19.90' currency = 'EUR' default_quantity = 2 unit = 'L' )
*  ( item_id = 'A0018' item_description = 'Car inspection' price = '120.00' currency = 'EUR' default_quantity = 1 unit = 'EA' )
*  ( item_id = 'A0019' item_description = 'Air conditioning service' price = '89.00' currency = 'EUR' default_quantity = 1 unit = 'EA' )
*  ( item_id = 'A0020' item_description = 'Tire replacement' price = '60.00' currency = 'EUR' default_quantity = 4 unit = 'EA' ) ) ) .
*    out->write( 'Successfully!' ).
*


  ENDMETHOD.
ENDCLASS.
