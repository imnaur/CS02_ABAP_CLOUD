CLASS lhc_Settings DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      REQUEST requested_authorizations FOR Settings RESULT result.

    METHODS validateFyStartMonth FOR VALIDATE ON SAVE
       keys FOR Settings~validateFyStartMonth.

    METHODS validateRegex FOR VALIDATE ON SAVE
       keys FOR Settings~validateRegex.

ENDCLASS.

CLASS lhc_Settings IMPLEMENTATION.

  METHOD get_global_authorizations.

  ENDMETHOD.

  METHOD validateRegex.

    READ ENTITIES OF zr_cs02_settings IN LOCAL MODE
      ENTITY Settings
      FIELDS ( EmailRegex ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_settings).

    LOOP AT lt_settings INTO DATA(ls_settings).

      APPEND VALUE #( %tky = ls_settings-%tky  %state_area = 'VALIDATE_REGEX' )
        TO reported-settings.

      CHECK ls_settings-EmailRegex IS NOT INITIAL.

      TRY.
          cl_abap_regex=>create_pcre( pattern = ls_settings-EmailRegex ).
        CATCH cx_sy_regex.
          APPEND VALUE #( %tky = ls_settings-%tky ) TO failed-settings.
          APPEND VALUE #( %tky        = ls_settings-%tky
                          %state_area = 'VALIDATE_REGEX'
                          %msg        = new_message( id       = 'ZCS02_IMPORT'
                                                     number   = '016'
                                                     severity = if_abap_behv_message=>severity-error
                                                     v1       = ls_settings-EmailRegex )
                          %element-EmailRegex = if_abap_behv=>mk-on )
            TO reported-settings.
      ENDTRY.

    ENDLOOP.

  ENDMETHOD.

  METHOD validateFyStartMonth.

    READ ENTITIES OF zr_cs02_settings IN LOCAL MODE
      ENTITY Settings
      FIELDS ( FyStartMonth ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_settings).

    LOOP AT lt_settings INTO DATA(ls_settings).

      APPEND VALUE #( %tky = ls_settings-%tky  %state_area = 'VALIDATE_FYMONTH' )
        TO reported-settings.

      IF ls_settings-FyStartMonth < '01' OR ls_settings-FyStartMonth > '12'.
        APPEND VALUE #( %tky = ls_settings-%tky ) TO failed-settings.
        APPEND VALUE #( %tky        = ls_settings-%tky
                        %state_area = 'VALIDATE_FYMONTH'
                        %msg        = new_message( id       = 'ZCS02_IMPORT'
                                                   number   = '017'
                                                   severity = if_abap_behv_message=>severity-error
                                                   v1       = ls_settings-FyStartMonth )
                        %element-FyStartMonth = if_abap_behv=>mk-on )
          TO reported-settings.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
