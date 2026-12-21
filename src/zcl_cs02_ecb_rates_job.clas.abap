CLASS zcl_cs02_ecb_rates_job DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_apj_dt_exec_object.
    INTERFACES if_apj_rt_exec_object.

  PRIVATE SECTION.
    METHODS add_job_text
      IMPORTING im_o_log      TYPE REF TO if_bali_log
                im_v_severity TYPE if_bali_constants=>ty_severity
                im_v_text     TYPE string.

ENDCLASS.

CLASS zcl_cs02_ecb_rates_job IMPLEMENTATION.

  METHOD if_apj_dt_exec_object~get_parameters.
    CLEAR: et_parameter_def, et_parameter_val.
  ENDMETHOD.

  METHOD if_apj_rt_exec_object~execute.

    DATA lv_text TYPE string.

    TRY.
        DATA(lo_log) = cl_bali_log=>create_with_header(
                         cl_bali_header_setter=>create( object    = 'ZCS02_IMPORT'
                                                        subobject = 'RATES' ) ).
      CATCH cx_bali_runtime INTO DATA(lx_bali).
        zcl_cs02_logger=>log_warning( |{ TEXT-001 } { lx_bali->get_text( ) }| ).
    ENDTRY.

    TRY.
        DATA(ls_result) = NEW zcl_cs02_ecb_rates( )->load_auto( ).
        COMMIT WORK.

        IF ls_result-read > 0.
          MESSAGE i019(zcs02_import)
            WITH ls_result-read ls_result-saved
            INTO lv_text.
          add_job_text( im_o_log      = lo_log
                        im_v_severity = if_bali_constants=>c_severity_status
                        im_v_text     = lv_text ).
        ELSE.
          MESSAGE w020(zcs02_import) INTO lv_text.
          add_job_text( im_o_log      = lo_log
                        im_v_severity = if_bali_constants=>c_severity_warning
                        im_v_text     = lv_text ).
        ENDIF.

      CATCH cx_root INTO DATA(lx_error).
        ROLLBACK WORK.
        zcl_cs02_logger=>log_error( |{ TEXT-002 } { lx_error->get_text( ) }| ).
        COMMIT WORK.
        add_job_text( im_o_log      = lo_log
                      im_v_severity = if_bali_constants=>c_severity_error
                      im_v_text     = |{ TEXT-002 } { lx_error->get_text( ) }| ).
    ENDTRY.

    IF lo_log IS BOUND.
      TRY.
          cl_bali_log_db=>get_instance( )->save_log( log = lo_log
                                                     assign_to_current_appl_job = abap_true ).
        CATCH cx_bali_runtime INTO lx_bali.
          zcl_cs02_logger=>log_warning( |{ TEXT-003 } { lx_bali->get_text( ) }| ).
          COMMIT WORK.
      ENDTRY.
    ENDIF.

  ENDMETHOD.

  METHOD add_job_text.
    CHECK im_o_log IS BOUND.
    TRY.
        im_o_log->add_item( cl_bali_free_text_setter=>create( severity = im_v_severity
                                                              text     = CONV #( im_v_text ) ) ).
      CATCH cx_bali_runtime.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
