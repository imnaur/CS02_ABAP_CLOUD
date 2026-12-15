CLASS zcl_cs02_import_badi_default DEFINITION PUBLIC FINAL CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES zif_cs02_import_badi .

ENDCLASS.

CLASS zcl_cs02_import_badi_default IMPLEMENTATION.

  METHOD zif_cs02_import_badi~after_import.

    zcl_cs02_logger=>log_info(  |BAdI after_import: { im_v_new_addresses } neue Adressen, | &&
                                |{ im_v_duplicates } Duplikate, { lines( im_t_error_ids ) } Fehlerzeilen| ).

  ENDMETHOD.

ENDCLASS.
