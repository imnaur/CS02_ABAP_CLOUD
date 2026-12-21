CLASS zcl_cs02_import_badi_default DEFINITION PUBLIC FINAL CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES zif_cs02_import_badi .

ENDCLASS.

CLASS zcl_cs02_import_badi_default IMPLEMENTATION.

  METHOD zif_cs02_import_badi~after_import.

    zcl_cs02_logger=>log_info(  |BAdI { TEXT-001 } { im_v_new_addresses } { TEXT-002 }, | &&
                                |{ im_v_duplicates } { TEXT-003 }, { lines( im_t_error_ids ) } { TEXT-004 }| ).

  ENDMETHOD.

ENDCLASS.
