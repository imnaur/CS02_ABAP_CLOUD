CLASS lcl_buffer DEFINITION.

  PUBLIC SECTION.
    CLASS-DATA accepted TYPE STANDARD TABLE OF zcs02_imports WITH EMPTY KEY.
    CLASS-DATA discarded TYPE string_table.

ENDCLASS.


CLASS lhc_zr_cs02_imports DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR ImportRow
        RESULT result.

    METHODS Uebernehmen FOR MODIFY
      IMPORTING keys FOR ACTION ImportRow~Uebernehmen RESULT result.

    METHODS Verwerfen FOR MODIFY
      IMPORTING keys FOR ACTION ImportRow~Verwerfen RESULT result.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR importrow RESULT result.

ENDCLASS.

CLASS lhc_zr_cs02_imports IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.


  METHOD uebernehmen.

    READ ENTITIES OF zr_cs02_imports IN LOCAL MODE
    ENTITY ImportRow
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(rows).

    DATA(lo_import) = NEW zcl_cs02_customer_import(  ).

    LOOP AT rows INTO DATA(row).

      DATA(ls_db) = CORRESPONDING zcs02_imports( row MAPPING FROM ENTITY ).
      DATA(lv_error) = lo_import->check_row( ls_db ).

      IF lv_error IS NOT INITIAL.
        APPEND VALUE #( %tky = row-%tky ) TO failed-importrow.
        APPEND VALUE #( %tky = row-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = lv_error
                               ) ) TO reported-importrow.
        CONTINUE.
      ENDIF.

      APPEND ls_db TO lcl_buffer=>accepted.

      MODIFY ENTITIES OF zr_cs02_imports IN LOCAL MODE
      ENTITY ImportRow
      UPDATE FIELDS ( IsProcessed )
      WITH VALUE #( ( %tky = row-%tky IsProcessed = abap_true ) ).

      row-IsProcessed = abap_true.
      APPEND VALUE #( %tky = row-%tky %param = row ) TO result.

      APPEND VALUE #( %tky = row-%tky
                      %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-success
                               text     = 'Row successfully imported.'
                             ) ) TO reported-importrow.
    ENDLOOP.
  ENDMETHOD.

  METHOD verwerfen.

    READ ENTITIES OF zr_cs02_imports IN LOCAL MODE
      ENTITY ImportRow ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(rows).

    LOOP AT rows INTO DATA(row) WHERE IsProcessed = abap_false.

      MODIFY ENTITIES OF zr_cs02_imports IN LOCAL MODE
        ENTITY ImportRow UPDATE FIELDS ( IsProcessed )
        WITH VALUE #( ( %tky = row-%tky IsProcessed = abap_true ) ).

      APPEND |Import row { row-ImportID } discarded| TO lcl_buffer=>discarded.

      row-IsProcessed = abap_true.
      APPEND VALUE #( %tky = row-%tky %param = row ) TO result.

      APPEND VALUE #( %tky = row-%tky
                      %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information
                      text = 'Row discarded and written in log.' ) ) TO reported-importrow.

    ENDLOOP.

  ENDMETHOD.

  METHOD get_instance_features.

    READ ENTITIES OF zr_cs02_imports IN LOCAL MODE
    ENTITY ImportRow
    FIELDS ( IsProcessed ) WITH CORRESPONDING #( keys )
    RESULT DATA(rows).

    LOOP AT rows INTO DATA(row).
      IF row-IsProcessed = abap_true.
        DATA(lv_state) = if_abap_behv=>fc-o-disabled. "grey buttons - not active
      ELSE.
        lv_state = if_abap_behv=>fc-o-enabled. "active buttons
      ENDIF.
      APPEND VALUE #( %tky = row-%tky
                      %action-Uebernehmen = lv_state
                      %action-Verwerfen = lv_state ) TO result.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.

CLASS lsc_imports DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.
    METHODS save_modified REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.
ENDCLASS.

CLASS lsc_imports IMPLEMENTATION.
  METHOD save_modified.
    DATA(lo_import) = NEW zcl_cs02_customer_import(  ).
    TRY.
        LOOP AT lcl_buffer=>accepted INTO DATA(ls_row).
          lo_import->create_from_row( ls_row ).
        ENDLOOP.
      CATCH cx_number_ranges cx_uuid_error INTO DATA(lx_error).
        RAISE SHORTDUMP lx_error.
    ENDTRY.
    LOOP AT lcl_buffer=>discarded INTO DATA(lv_row).
      zcl_cs02_logger=>log_info( lv_row ).
    ENDLOOP.
    CLEAR: lcl_buffer=>accepted, lcl_buffer=>discarded.
  ENDMETHOD.

  METHOD cleanup_finalize.
    CLEAR: lcl_buffer=>accepted, lcl_buffer=>discarded.
  ENDMETHOD.
ENDCLASS.





