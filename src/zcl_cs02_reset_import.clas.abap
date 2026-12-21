CLASS zcl_cs02_reset_import DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs02_reset_import IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

*    DELETE FROM zcs02_settings.
    DELETE FROM zcs02_imports.
    DELETE FROM zcs02_contact.
    DELETE FROM zcs02_address.
    DELETE FROM zcs02_customers.

    COMMIT WORK.

    TRY.
        cl_numberrange_intervals=>delete(
          EXPORTING interval  = VALUE #( ( nrrangenr  = '01'
                                           fromnumber = '000001'
                                           tonumber   = '999999'
                                           procind    = 'D' ) )
                    object    = 'ZCS02_CUST'
                    subobject = space
          IMPORTING error     = DATA(lv_error) ).

        IF lv_error IS INITIAL.
          COMMIT WORK.
          out->write( `Intervall gelöscht.` ).
        ELSE.
          ROLLBACK WORK.
          out->write( `Intervall konnte nicht gelöscht werden.` ).
        ENDIF.

      CATCH cx_number_ranges INTO DATA(lx_nr).
        out->write( lx_nr->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
