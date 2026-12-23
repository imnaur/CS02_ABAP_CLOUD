CLASS lhc_zr_cs02_statistic DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR Statistic
        RESULT result,
      validateClass FOR VALIDATE ON SAVE
       keys FOR Statistic~validateClass.

    METHODS validateOneActive FOR VALIDATE ON SAVE
       keys FOR Statistic~validateOneActive.

    METHODS validateDuplicate FOR VALIDATE ON SAVE
       keys FOR Statistic~validateDuplicate.

ENDCLASS.

CLASS lhc_zr_cs02_statistic IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD validateClass.

    READ ENTITIES OF zr_cs02_statistic IN LOCAL MODE
      ENTITY Statistic
        FIELDS ( InterfaceName ClassName )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_stat).

    LOOP AT lt_stat INTO DATA(ls_stat).

      APPEND VALUE #( %tky = ls_stat-%tky %state_area = 'VALIDATE_CLASS' ) TO reported-statistic.

      TRY.
          zcl_statistics02_factory=>check_class(
            im_v_class     = to_upper( ls_stat-ClassName )
            im_v_interface = to_upper( ls_stat-InterfaceName ) ).
        CATCH zcx_cs02_statistics INTO DATA(lx_stat).
          APPEND VALUE #( %tky = ls_stat-%tky ) TO failed-statistic.
          APPEND VALUE #( %tky               = ls_stat-%tky
                          %state_area        = 'VALIDATE_CLASS'
                          %msg               = new_message( id       = 'ZCS02_IMPORT'
                                                            number   = lx_stat->if_t100_message~t100key-msgno
                                                            severity = if_abap_behv_message=>severity-error
                                                            v1       = lx_stat->mv_class
                                                            v2       = lx_stat->mv_interface )
                          %element-ClassName = if_abap_behv=>mk-on ) TO reported-statistic.
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

  METHOD validateOneActive.

    READ ENTITIES OF zr_cs02_statistic IN LOCAL MODE
      ENTITY Statistic
        FIELDS ( InterfaceName IsActive )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_stat).

    LOOP AT lt_stat INTO DATA(ls_stat).
      APPEND VALUE #( %tky = ls_stat-%tky %state_area = 'VALIDATE_ACTIVE' ) TO reported-statistic.

      CHECK ls_stat-IsActive = abap_true.

      SELECT SINGLE @abap_true
        FROM zcs02_statistic
        WHERE interface_name = @ls_stat-InterfaceName
          AND is_active      = @abap_true
          AND stat_id       <> @ls_stat-StatID
        INTO @DATA(lv_exists).

      IF sy-subrc = 0.
        APPEND VALUE #( %tky = ls_stat-%tky ) TO failed-statistic.
        APPEND VALUE #( %tky              = ls_stat-%tky
                        %state_area       = 'VALIDATE_ACTIVE'
                        %msg              = new_message( id       = 'ZCS02_IMPORT'
                                                         number   = '024'
                                                         severity = if_abap_behv_message=>severity-error
                                                         v1       = ls_stat-InterfaceName )
                        %element-IsActive = if_abap_behv=>mk-on ) TO reported-statistic.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD validateDuplicate.

    READ ENTITIES OF zr_cs02_statistic IN LOCAL MODE
      ENTITY Statistic
        FIELDS ( InterfaceName ClassName )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_stat).

    LOOP AT lt_stat INTO DATA(ls_stat).
      APPEND VALUE #( %tky = ls_stat-%tky %state_area = 'VALIDATE_DUPLICATE' ) TO reported-statistic.

      SELECT SINGLE @abap_true
        FROM zcs02_statistic
        WHERE interface_name = @ls_stat-InterfaceName
          AND class_name     = @ls_stat-ClassName
          AND stat_id       <> @ls_stat-StatID
        INTO @DATA(lv_exists).

      IF sy-subrc = 0.
        APPEND VALUE #( %tky = ls_stat-%tky ) TO failed-statistic.
        APPEND VALUE #( %tky               = ls_stat-%tky
                        %state_area        = 'VALIDATE_DUPLICATE'
                        %msg               = new_message( id       = 'ZCS02_IMPORT'
                                                          number   = '025'
                                                          severity = if_abap_behv_message=>severity-error
                                                          v1       = ls_stat-ClassName
                                                          v2       = ls_stat-InterfaceName )
                        %element-ClassName = if_abap_behv=>mk-on ) TO reported-statistic.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
