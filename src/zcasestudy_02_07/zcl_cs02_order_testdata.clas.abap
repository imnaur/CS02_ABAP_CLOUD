CLASS zcl_cs02_order_testdata DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun.

  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.



CLASS zcl_cs02_order_testdata IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    DATA lt_orders TYPE STANDARD TABLE OF zcs02_custorders
                   WITH EMPTY KEY.

    DATA lt_items TYPE STANDARD TABLE OF zcs02_orderitems
                  WITH EMPTY KEY.

    DATA lv_order_item TYPE zcst2_order_item.
    DATA lv_item_number TYPE n LENGTH 3.
    DATA lv_order_total TYPE zcst2_order_total.
    DATA lv_timestamp TYPE timestampl.

    " Sprachunabhängige Kennzeichnung der Testdaten
    CONSTANTS lc_test_info TYPE zcst2_info
                          VALUE 'DM-07 Test Order' ##NO_TEXT.

    TRY.

        " Vorhandene Testbestellungen prüfen
        SELECT SINGLE order_id
          FROM zcs02_custorders
          WHERE info = @lc_test_info
          INTO @DATA(lv_existing_order).

        IF sy-subrc = 0.

          out->write( TEXT-001 ).
          RETURN.

        ENDIF.

        " Beliebige drei Kunden ohne weitere Filter lesen
        SELECT customer_id
          FROM zcs02_customers
          ORDER BY customer_id
          INTO TABLE @DATA(lt_customers)
          UP TO 3 ROWS. "#EC CI_NOWHERE

        IF lines( lt_customers ) < 3.

          out->write( TEXT-002 ).
          RETURN.

        ENDIF.

        " Alle Bestellstatus für DM-07 erforderlich
        SELECT status
          FROM zcs02_status
          ORDER BY status
          INTO TABLE @DATA(lt_status). "#EC CI_NOWHERE

        IF lines( lt_status ) <> 5.

          out->write( TEXT-003 ).
          RETURN.

        ENDIF.

        DATA(lv_status_index) = 0.

        GET TIME STAMP FIELD lv_timestamp.

        " Bestellungen je Kunde erzeugen
        LOOP AT lt_customers INTO DATA(ls_customer).

          DO 2 TIMES.

            DATA(lv_order_id) =
              zcl_cs02_number_generator=>get_order_number( ).

            lv_status_index = lv_status_index + 1.

            IF lv_status_index > lines( lt_status ).

              lv_status_index = 1.

            ENDIF.

            DATA(ls_status) = lt_status[ lv_status_index ].

            CLEAR lv_order_total.

            " Drei Positionen je Bestellung erzeugen
            DO 3 TIMES.

              " Positionsnummer formatieren
              lv_item_number = sy-index.
              lv_order_item = lv_item_number.

              DATA(ls_item) = VALUE zcs02_orderitems(

                client                = sy-mandt
                order_id              = lv_order_id
                order_item            = lv_order_item
                customer_id           = ls_customer-customer_id

                item_id = SWITCH #( sy-index
                  WHEN 1 THEN 'L000000001'
                  WHEN 2 THEN 'L000000002'
                  WHEN 3 THEN 'L000000003' )

                item_description = SWITCH #( sy-index
                  WHEN 1 THEN TEXT-004
                  WHEN 2 THEN TEXT-005
                  WHEN 3 THEN TEXT-006 )

                quantity              = 2
                unit                  = 'ST'
                price                 = 50
                currency              = 'EUR'
                info                  = lc_test_info
                created_by            = sy-uname
                created_at            = lv_timestamp
                last_changed_by       = sy-uname
                last_changed_at       = lv_timestamp
                local_last_changed_at = lv_timestamp

              ).

              " Positionssumme berechnen
              ls_item-item_total =
                ls_item-quantity * ls_item-price.

              lv_order_total =
                lv_order_total + ls_item-item_total.

              APPEND ls_item TO lt_items.

            ENDDO.

            " Bestellkopf vorbereiten
            APPEND VALUE zcs02_custorders(

              client                = sy-mandt
              order_id              = lv_order_id
              customer_id           = ls_customer-customer_id
              order_date            = cl_abap_context_info=>get_system_date( )
              order_total           = lv_order_total
              currency              = 'EUR'
              discount              = 0
              info                  = lc_test_info
              status                = ls_status-status
              created_by            = sy-uname
              created_at            = lv_timestamp
              last_changed_by       = sy-uname
              last_changed_at       = lv_timestamp
              local_last_changed_at = lv_timestamp

            ) TO lt_orders.

          ENDDO.

        ENDLOOP.

        " Bestellungen speichern
        INSERT zcs02_custorders FROM TABLE @lt_orders.

        IF sy-subrc <> 0.

          ROLLBACK WORK.
          out->write( TEXT-007 ).
          RETURN.

        ENDIF.

        " Bestellpositionen speichern
        INSERT zcs02_orderitems FROM TABLE @lt_items.

        IF sy-subrc <> 0.

          ROLLBACK WORK.
          out->write( TEXT-008 ).
          RETURN.

        ENDIF.

        COMMIT WORK.

        " Ergebnis ausgeben
        out->write( TEXT-009 ).

        out->write( |{ TEXT-010 } { lines( lt_customers ) }| ).
        out->write( |{ TEXT-011 } { lines( lt_orders ) }| ).
        out->write( |{ TEXT-012 } { lines( lt_items ) }| ).

        out->write( lt_orders ).
        out->write( lt_items ).

      CATCH cx_number_ranges INTO DATA(lx_number).

        ROLLBACK WORK.
        out->write( lx_number->get_text( ) ).

      CATCH cx_sy_open_sql_db INTO DATA(lx_sql).

        ROLLBACK WORK.
        out->write( lx_sql->get_text( ) ).

    ENDTRY.

  ENDMETHOD.

ENDCLASS.
