CLASS zcl_cs02_test_import_fill DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun.

ENDCLASS.


CLASS zcl_cs02_test_import_fill IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    DATA lt_initial TYPE STANDARD TABLE OF zcs02_test_imp1
      WITH EMPTY KEY.

    DATA lt_update TYPE STANDARD TABLE OF zcs02_test_imp2
      WITH EMPTY KEY.

    DATA lv_now TYPE timestampl.

    GET TIME STAMP FIELD lv_now.

    DATA(lv_user) =
      cl_abap_context_info=>get_user_technical_name( ).


        " Erstimport
    lt_initial = VALUE #(

      ( uuid = '00000000000000000000000000000001'
        import = '"Test Alpha GmbH";"Hauptstr. 1";"32545";"Bad Oeynhausen";"";"05731";"111111"' )

      ( uuid = '00000000000000000000000000000002'
        import = '"Test Beta GmbH";"Gartenstr. 2";"32423";"Minden";"";"0571";"222222"' )

      ( uuid = '00000000000000000000000000000003'
        import = '"Test Gamma GmbH";"Parkstr. 3";"33602";"Bielefeld";"Email";"gamma@example.com";""' )

      ( uuid = '00000000000000000000000000000004'
        import = '"Test Delta GmbH";"Lindenstr. 4";"32052";"Herford";"";"05221";"444444"' )

      ( uuid = '00000000000000000000000000000005'
        import = '"Test Epsilon GmbH";"Marktstr. 5";"22159";"Hamburg";"";"040";"555555"' )

    ) ##NO_TEXT.

    " Zweiter Import
    lt_update = VALUE #(

      " Telefonnummer ändern
      ( uuid = '00000000000000000000000000000001'
        import = '"Test Alpha GmbH";"Hauptstr. 1";"32545";"Bad Oeynhausen";"";"05731";"999999"' )

      " Bestehende Adresse
      ( uuid = '00000000000000000000000000000002'
        import = '"Test Beta GmbH";"Gartenstr. 2";"32423";"Minden";"";"0571";"222222"' )

      " Bestehende E-Mail
      ( uuid = '00000000000000000000000000000003'
        import = '"Test Gamma GmbH";"Parkstr. 3";"33602";"Bielefeld";"Email";"gamma@example.com";""' )

      " Unveränderter Kunde
      ( uuid = '00000000000000000000000000000004'
        import = '"Test Delta GmbH";"Lindenstr. 4";"32052";"Herford";"";"05221";"444444"' )

      " Bestehender Kontakt
      ( uuid = '00000000000000000000000000000005'
        import = '"Test Epsilon GmbH";"Marktstr. 5";"22159";"Hamburg";"";"040";"555555"' )

      " Zusätzliche Adresse
      ( uuid = '00000000000000000000000000000006'
        import = '"Test Beta GmbH";"Bahnhofstr. 8";"32545";"Bad Oeynhausen";"";"0571";"222222"' )

      " Zusätzliches Kommunikationsmedium
      ( uuid = '00000000000000000000000000000007'
        import = '"Test Gamma GmbH";"Parkstr. 3";"33602";"Bielefeld";"Telefax";"0521";"333333"' )

      " Unbekanntes Kommunikationsmedium
      ( uuid = '00000000000000000000000000000008'
        import = '"Test Epsilon GmbH";"Marktstr. 5";"22159";"Hamburg";"Telegram";"040";"888888"' )

      " Neuer Kunde
      ( uuid = '00000000000000000000000000000009'
        import = '"Test Zeta GmbH";"Schulstr. 6";"32657";"Lemgo";"";"05261";"666666"' )

    ) ##NO_TEXT.
    " Verwaltungsfelder setzen
    LOOP AT lt_initial ASSIGNING FIELD-SYMBOL(<ls_initial>).

      <ls_initial>-client                = sy-mandt.
      <ls_initial>-local_created_by      = lv_user.
      <ls_initial>-local_created_at      = lv_now.
      <ls_initial>-local_last_changed_by = lv_user.
      <ls_initial>-local_last_changed_at = lv_now.
      <ls_initial>-last_changed_at       = lv_now.

    ENDLOOP.

    LOOP AT lt_update ASSIGNING FIELD-SYMBOL(<ls_update>).

      <ls_update>-client                = sy-mandt.
      <ls_update>-local_created_by      = lv_user.
      <ls_update>-local_created_at      = lv_now.
      <ls_update>-local_last_changed_by = lv_user.
      <ls_update>-local_last_changed_at = lv_now.
      <ls_update>-last_changed_at       = lv_now.

    ENDLOOP.

    TRY.

        " Testdaten speichern
        MODIFY zcs02_test_imp1 FROM TABLE @lt_initial.

        DATA(lv_initial) = sy-dbcnt.

        MODIFY zcs02_test_imp2 FROM TABLE @lt_update.

        DATA(lv_update) = sy-dbcnt.

        COMMIT WORK.

        " Ergebnis ausgeben
        " Ergebnis ausgeben
out->write(
  |ZCS02_TEST_IMP1: { lv_initial } { TEXT-001 }| ).

out->write(
  |ZCS02_TEST_IMP2: { lv_update } { TEXT-001 }| ).

      CATCH cx_sy_open_sql_db INTO DATA(lx_error).

        ROLLBACK WORK.

        out->write( lx_error->get_text( ) ).

    ENDTRY.

  ENDMETHOD.

ENDCLASS.
