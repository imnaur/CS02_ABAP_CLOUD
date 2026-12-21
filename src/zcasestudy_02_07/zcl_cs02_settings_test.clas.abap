CLASS zcl_cs02_settings_test DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun.

  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.



CLASS zcl_cs02_settings_test IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    " Vorhandene Einstellungen prüfen
    SELECT SINGLE *
      FROM zcs02_settings
      INTO @DATA(ls_existing_settings).

    IF sy-subrc = 0.
      out->write( 'Settings already exist.' ).
      out->write( ls_existing_settings ).
      RETURN.
    ENDIF.

    " Testdaten vorbereiten
    DATA(ls_settings) = VALUE zcs02_settings(
      client             = sy-mandt
      settings_id        = 1
      email_regex        = '^[A-Za-z0-9._%+-]+@([A-Za-z0-9-]+\.)+[A-Za-z]{2,}$'
      email_check_active = abap_true
      default_language   = 'D'
      default_country    = 'DE'
      fy_start_month     = '01'
    ).

    " Einstellungen speichern
    TRY.

        INSERT zcs02_settings FROM @ls_settings.

        IF sy-subrc = 0.

          COMMIT WORK.

          out->write( 'Settings successfully created.' ).
          out->write( ls_settings ).

        ELSE.

          out->write( 'Settings could not be created.' ).

        ENDIF.

      CATCH cx_sy_open_sql_db INTO DATA(lx_sql).

        out->write( lx_sql->get_text( ) ).

    ENDTRY.

*    SELECT SINGLE * FROM zcs02_settings
*      WHERE settings_id = @space
*      INTO @DATA(ls_settings).
*
*    IF sy-subrc = 0.
*      DELETE zcs02_settings FROM @ls_settings.
*      ls_settings-settings_id = '1'.
*      INSERT zcs02_settings FROM @ls_settings.
*      out->write( |Settings-Zeile auf ID 1 umgestellt (subrc { sy-subrc })| ).
*    ELSE.
*      out->write( 'Keine Zeile mit leerer ID gefunden' ).
*    ENDIF.

  ENDMETHOD.

ENDCLASS.
