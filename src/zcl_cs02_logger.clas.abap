CLASS zcl_cs02_logger DEFINITION PUBLIC FINAL CREATE PRIVATE.

  PUBLIC SECTION.

    CONSTANTS:
      cv_info    TYPE zcst2_log_type VALUE 'I',
      cv_warning TYPE zcst2_log_type VALUE 'W',
      cv_error   TYPE zcst2_log_type VALUE 'E'.

    CLASS-METHODS log_info
      IMPORTING im_v_message TYPE csequence.

    CLASS-METHODS log_warning
      IMPORTING im_v_message TYPE csequence.

    CLASS-METHODS log_error
      IMPORTING im_v_message TYPE csequence.

    CLASS-METHODS write_log
      IMPORTING im_v_message TYPE csequence
                im_v_type    TYPE zcst2_log_type DEFAULT cv_info.

ENDCLASS.

CLASS zcl_cs02_logger IMPLEMENTATION.

  METHOD write_log.

    DATA ls_log TYPE zcs02_log.

    TRY.
        ls_log-log_id = cl_system_uuid=>create_uuid_x16_static(  ).
      CATCH cx_uuid_error.
        RETURN.
    ENDTRY.

    ls_log-log_type = im_v_type.
    ls_log-log_comment = im_v_message.
    GET TIME STAMP FIELD ls_log-log_timestamp.

    INSERT zcs02_log FROM @ls_log.

  ENDMETHOD.

  METHOD log_info.
    write_log( im_v_message = im_v_message im_v_type = cv_info ).
  ENDMETHOD.

  METHOD log_warning.
    write_log( im_v_message = im_v_message im_v_type = cv_warning ).
  ENDMETHOD.

  METHOD log_error.
    write_log( im_v_message = im_v_message im_v_type = cv_error ).
  ENDMETHOD.

ENDCLASS.
