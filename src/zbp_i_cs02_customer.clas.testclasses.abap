*"* use this source file for your ABAP unit test classes
CLASS ltc_foreign_key DEFINITION
  FINAL
  FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.

    METHODS valid_customer FOR TESTING.
    METHODS invalid_customer FOR TESTING.
    METHODS teardown.

ENDCLASS.


CLASS ltc_foreign_key IMPLEMENTATION.

  METHOD valid_customer.

    " Vorhandenen Kunden lesen
    SELECT SINGLE customer_id
      FROM zcs02_customers
      WHERE customer_id = '000001'
      INTO @DATA(lv_customer_id).

    cl_abap_unit_assert=>assert_equals(
      act = sy-subrc
      exp = 0 ).

    " Adresse zum Kunden anlegen
    MODIFY ENTITIES OF ZI_CS02_CUSTOMER
      IN LOCAL MODE

      ENTITY Customer
      CREATE BY \_Addresses
      FIELDS ( Street Postcode City Country )

      WITH VALUE #(
        ( CustomerId = lv_customer_id
          %target = VALUE #(
            ( %cid     = 'A01'
              Street   = 'Test Street 1'
              Postcode = '22159'
              City     = 'Hamburg'
              Country  = 'DE' )
          )
        )
      )

      MAPPED DATA(ls_mapped)
      FAILED DATA(ls_failed)
      REPORTED DATA(ls_reported).

    " Erfolgreiche Erstellung prüfen
    cl_abap_unit_assert=>assert_initial(
      act = ls_failed ).

    cl_abap_unit_assert=>assert_not_initial(
      act = ls_mapped-address ).

  ENDMETHOD.


  METHOD invalid_customer.

    DATA lv_customer_id TYPE zcst2_customer_id
                        VALUE '999999'.

    " Sicherstellen, dass der Kunde nicht existiert
    SELECT SINGLE customer_id
      FROM zcs02_customers
      WHERE customer_id = @lv_customer_id
      INTO @DATA(lv_existing_customer).

    cl_abap_unit_assert=>assert_equals(
      act = sy-subrc
      exp = 4 ).

    " Adresse ohne vorhandenen Kunden anlegen
    MODIFY ENTITIES OF ZI_CS02_CUSTOMER
      IN LOCAL MODE

      ENTITY Customer
      CREATE BY \_Addresses
      FIELDS ( Street Postcode City Country )

      WITH VALUE #(
        ( CustomerId = lv_customer_id
          %target = VALUE #(
            ( %cid     = 'A02'
              Street   = 'Test Street 2'
              Postcode = '22159'
              City     = 'Hamburg'
              Country  = 'DE' )
          )
        )
      )

      MAPPED DATA(ls_mapped)
      FAILED DATA(ls_failed)
      REPORTED DATA(ls_reported).

    " Ablehnung prüfen
    cl_abap_unit_assert=>assert_not_initial(
      act = ls_failed-address ).

    cl_abap_unit_assert=>assert_initial(
      act = ls_mapped-address ).

  ENDMETHOD.


  METHOD teardown.

    " Transaktionspuffer zurücksetzen
    ROLLBACK ENTITIES.

  ENDMETHOD.

ENDCLASS.
