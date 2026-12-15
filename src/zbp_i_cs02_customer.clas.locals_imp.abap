CLASS lhc_Customer DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      keys REQUEST requested_authorizations FOR Customer RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      REQUEST requested_authorizations FOR Customer RESULT result.

    METHODS earlynumbering_create FOR NUMBERING
       entities FOR CREATE Customer.

ENDCLASS.

CLASS lhc_Customer IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.
  LOOP AT entities INTO DATA(ls_entity).

    " Vorhandene Kundennummer übernehmen
    IF ls_entity-CustomerId IS NOT INITIAL.

      APPEND VALUE #(
        %cid       = ls_entity-%cid
        CustomerId = ls_entity-CustomerId
      ) TO mapped-customer.

      CONTINUE.

    ENDIF.

    TRY.

        " Neue Kundennummer erzeugen
        DATA(lv_customer_id) =
          zcl_cs02_number_generator=>get_customer_number( ).

        " Kundennummer zuordnen
        APPEND VALUE #(
          %cid       = ls_entity-%cid
          CustomerId = lv_customer_id
        ) TO mapped-customer.

      CATCH cx_number_ranges INTO DATA(lx_error).



        " Erstellung ablehnen
        APPEND VALUE #(
          %cid = ls_entity-%cid
        ) TO failed-customer.

        " Fehlermeldung zurückgeben
        APPEND VALUE #(
          %cid = ls_entity-%cid
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text     = lx_error->get_text( ) )
        ) TO reported-customer.

    ENDTRY.

  ENDLOOP.


  ENDMETHOD.

ENDCLASS.
