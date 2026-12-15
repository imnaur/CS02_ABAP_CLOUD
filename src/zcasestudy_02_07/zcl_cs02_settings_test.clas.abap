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
      email_regex        = '^XYZ$'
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

  ENDMETHOD.

ENDCLASS.
