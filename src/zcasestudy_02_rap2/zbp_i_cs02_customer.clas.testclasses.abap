*"* use this source file for your ABAP unit test classes

CLASS ltc_foreign_key DEFINITION
  FINAL
  FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.

    " CDS-Testumgebung
    CLASS-DATA sa_o_env TYPE REF TO if_cds_test_environment.

    CLASS-METHODS:
      class_setup,
      class_teardown.

    METHODS:
      setup,
      valid_customer FOR TESTING,
      invalid_customer FOR TESTING,
      teardown.

ENDCLASS.


CLASS ltc_foreign_key IMPLEMENTATION.

  METHOD class_setup.

    " Testumgebung erstellen
    sa_o_env = cl_cds_test_environment=>create_for_multiple_cds(
      VALUE #(
        ( i_for_entity = 'ZI_CS02_CUSTOMER' )
        ( i_for_entity = 'ZI_CS02_ADDRESS' )
        ( i_for_entity = 'ZI_CS02_CONTACT' )
      )
    ).

    sa_o_env->enable_double_redirection( ).

  ENDMETHOD.


  METHOD class_teardown.

    " Testumgebung entfernen
    sa_o_env->destroy( ).

  ENDMETHOD.


  METHOD setup.

    " Testtabellen leeren
    sa_o_env->clear_doubles( ).

    " Testkunden vorbereiten
    DATA lt_customers TYPE STANDARD TABLE OF zcs02_customers
                      WITH EMPTY KEY.

    lt_customers = VALUE #(
      ( client       = sy-mandt
        customer_id  = '000001'
        company_name = 'Test Customer' )
    ).

    " Testkunden einfügen
    sa_o_env->insert_test_data( lt_customers ).

  ENDMETHOD.


  METHOD valid_customer.

    " Vorhandenen Testkunden lesen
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
