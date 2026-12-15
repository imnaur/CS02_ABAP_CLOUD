CLASS zcl_cs02_logger_05 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CLASS-METHODS save_logg
      IMPORTING VALUE(i_error)   TYPE REF TO cx_root
      RETURNING VALUE(r_v_saved) TYPE abap_boolean.

ENDCLASS.



CLASS zcl_cs02_logger_05 IMPLEMENTATION.

  METHOD save_logg.

    DATA ls_logg TYPE zcs02_log.

    CHECK i_error IS BOUND.
    TRY.
        ls_logg-log_id = cl_system_uuid=>create_uuid_x16_static(  ).
      CATCH cx_uuid_error.
        RETURN.
    ENDTRY.

    GET TIME STAMP FIELD ls_logg-log_timestamp.
    ls_logg-log_comment = i_error->get_text(  ).

    INSERT zcs02_log FROM @ls_logg.
    r_v_saved = xsdbool( sy-subrc = 0 ).

  ENDMETHOD.

ENDCLASS.
