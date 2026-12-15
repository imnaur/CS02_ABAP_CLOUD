CLASS zcl_cs02_number_range_setup DEFINITION PUBLIC FINAL CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

ENDCLASS.

CLASS zcl_cs02_number_range_setup IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    DATA lt_interval  TYPE cl_numberrange_intervals=>nr_interval.

    TRY.

        " Prüfen, ob bereits ein Nummernkreisintervall existiert

        cl_numberrange_objects=>read(
        EXPORTING
        language = sy-langu
        object = 'ZCS02_CUST'
        IMPORTING
        interval_exists = DATA(lv_exists)
         ).

        IF lv_exists = abap_true.
          out->write( 'Number range interval already exists.'(001) ).

          " Vorhandene Intervalle lesen und ausgeben

          cl_numberrange_intervals=>read(
          EXPORTING
          object = 'ZCS02_CUST'
          nr_range_nr1 = space
          nr_range_nr2 = space
          subobject = space
          IMPORTING
          interval = DATA(lt_existing_intervals)
          ).

          out->write(  lt_existing_intervals ).

          RETURN.
        ENDIF.

        " Internes Nummernkreisintervall 01 definieren

        lt_interval = VALUE #( ( nrrangenr = '01'
                                 fromnumber = '000001'
                                 tonumber = '999999'
                                 externind = space
                                 procind = 'I' ) ).

        " Nummernkreisintervall anlegen

        cl_numberrange_intervals=>create(
        EXPORTING
            interval = lt_interval
            object = 'ZCS02_CUST'
            subobject = space
        IMPORTING
             error = DATA(lv_error)
             error_inf = DATA(ls_error)
             error_iv = DATA(lt_error_iv)
             warning = DATA(lv_warning)
        ).

        IF lv_error IS NOT INITIAL.

          " Bei Fehlern Änderungen zurückrollen

          ROLLBACK WORK.
          out->write( 'Error creating interval.'(002) ).
          out->write( ls_error ).
          out->write( lt_error_iv ).
        ELSE.

          " Erfolgreiche Änderungen speichern

          COMMIT WORK.
          out->write( 'Interval creation completed.'(003) ).

          " Eventuelle Warnungen ausgeben

          IF lv_warning IS NOT INITIAL.
            out->write( 'Warning returned during creation.'(004) ).
          ENDIF.
        ENDIF.

        " Nummernkreisspezifische Ausnahmen behandeln

      CATCH cx_number_ranges INTO DATA(lx_nr).
        ROLLBACK WORK.
        out->write( lx_nr->get_text(  ) ).

        " Sonstige Ausnahmen behandeln

      CATCH cx_root INTO DATA(lx_error).
        ROLLBACK WORK.
        out->write( lx_error->get_text(  ) ).

    ENDTRY.
  ENDMETHOD.

ENDCLASS.
