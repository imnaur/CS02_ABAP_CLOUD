CLASS zcl_cs2_t125_neg_test DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

ENDCLASS.


CLASS zcl_cs2_t125_neg_test IMPLEMENTATION.

METHOD if_oo_adt_classrun~main.

  GET TIME STAMP FIELD DATA(lv_ts).
  DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

  DATA(ls_order) = VALUE zcs02_custorders(
    order_id              = 'T12506'
    customer_id           = '000004'
    order_date            = cl_abap_context_info=>get_system_date( )
    order_total           = '50.00'
    currency              = 'EUR'
    status                = 'BA'
    info                  = 'T125 Negative Test'
    created_by            = lv_user
    created_at            = lv_ts
    last_changed_by       = lv_user
    last_changed_at       = lv_ts
    local_last_changed_at = lv_ts
  ).

  TRY.

      " Testbestellung anlegen
      INSERT zcs02_custorders FROM @ls_order.

      IF sy-subrc <> 0.
        ROLLBACK WORK.
        out->write( 'Testbestellung nicht angelegt.' ).
        RETURN.
      ENDIF.

      " Datenbankeintrag prüfen
      SELECT COUNT( * )
        FROM zcs02_custorders
        WHERE order_id = 'T12506'
          AND customer_id = '000004'
        INTO @DATA(lv_db_count).

      " Parametrisierte CDS View prüfen
      SELECT COUNT( * )
        FROM ZCST2CUST_ORDERS_R( p_customerid = '000004' )
        WHERE OrderId = 'T12506'
        INTO @DATA(lv_cds_count).

      " Testdaten zurückrollen
      ROLLBACK WORK.

      out->write( |Datenbank: { lv_db_count }| ).
      out->write( |CDS View: { lv_cds_count }| ).

      IF lv_db_count = 1 AND lv_cds_count = 0.
        out->write( 'Negativtest erfolgreich.' ).
      ELSE.
        out->write( 'Negativtest fehlgeschlagen.' ).
      ENDIF.

    CATCH cx_sy_open_sql_db INTO DATA(lx_error).
      ROLLBACK WORK.
      out->write( lx_error->get_text( ) ).

  ENDTRY.

ENDMETHOD.
ENDCLASS.
