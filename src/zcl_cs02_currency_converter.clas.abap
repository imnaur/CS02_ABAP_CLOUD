CLASS zcl_cs02_currency_converter DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

    CONSTANTS:
      BEGIN OF gc_mode,
        sap TYPE c LENGTH 1 VALUE 'S',
        own TYPE c LENGTH 1 VALUE 'O',
      END OF gc_mode,
      gc_rate_type_ecb TYPE zcst2_kurst VALUE 'EURX',
      gc_euro          TYPE waers       VALUE 'EUR'.

    CLASS-METHODS convert
      IMPORTING im_v_amount        TYPE zcs02_customers-sales_volume
                im_v_from          TYPE waers
                im_v_to            TYPE waers
                im_v_date          TYPE d
                im_v_rate_type     TYPE zcst2_kurst DEFAULT gc_rate_type_ecb
                im_v_mode          TYPE c DEFAULT gc_mode-own
      RETURNING VALUE(re_v_amount) TYPE zcs02_customers-sales_volume_target
      RAISING   zcx_cs02_currency.

  PRIVATE SECTION.
    CLASS-METHODS:
      convert_sap
        IMPORTING im_v_amount        TYPE zcs02_customers-sales_volume
                  im_v_from          TYPE waers
                  im_v_to            TYPE waers
                  im_v_date          TYPE d
                  im_v_rate_type     TYPE zcst2_kurst
        RETURNING VALUE(re_v_amount) TYPE zcs02_customers-sales_volume_target
        RAISING   cx_exchange_rates,

      get_own_rate
        IMPORTING im_v_from        TYPE waers
                  im_v_to          TYPE waers
                  im_v_date        TYPE d
                  im_v_rate_type   TYPE zcst2_kurst
        RETURNING VALUE(re_v_rate) TYPE decfloat34,

      get_direct_rate
        IMPORTING im_v_from        TYPE waers
                  im_v_to          TYPE waers
                  im_v_date        TYPE d
                  im_v_rate_type   TYPE zcst2_kurst
        RETURNING VALUE(re_v_rate) TYPE decfloat34.

ENDCLASS.

CLASS zcl_cs02_currency_converter IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    TYPES: BEGIN OF lty_case,
             amount TYPE zcs02_customers-sales_volume,
             from   TYPE waers,
             to     TYPE waers,
           END OF lty_case,
           lty_t_case TYPE STANDARD TABLE OF lty_case WITH EMPTY KEY.

    DATA(lv_today) = cl_abap_context_info=>get_system_date( ).

    DATA(lt_cases) = VALUE lty_t_case(
      ( amount = 1000 from = 'EUR' to = 'USD' )    " direkter Kurs
      ( amount = 1000 from = 'USD' to = 'EUR' )    " Kehrwert
      ( amount = 1000 from = 'USD' to = 'GBP' )    " Kreuzkurs über EUR
      ( amount = 1000 from = 'EUR' to = 'EUR' ) ). " gleiche Währung

    LOOP AT lt_cases INTO DATA(ls_case).
      TRY.
          DATA(lv_result) = convert( im_v_amount = ls_case-amount
                                     im_v_from   = ls_case-from
                                     im_v_to     = ls_case-to
                                     im_v_date   = lv_today ).
          out->write( |{ ls_case-amount } { ls_case-from } = { lv_result } { ls_case-to }| ).
        CATCH zcx_cs02_currency INTO DATA(lx).
          out->write( |{ ls_case-from } -> { ls_case-to }: { lx->get_text( ) }| ).
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

  METHOD convert.

    IF im_v_from = im_v_to.
      re_v_amount = im_v_amount.
      RETURN.
    ENDIF.

    CASE im_v_mode.

      WHEN gc_mode-sap.
        TRY.
            re_v_amount = convert_sap( im_v_amount    = im_v_amount
                                       im_v_from      = im_v_from
                                       im_v_to        = im_v_to
                                       im_v_date      = im_v_date
                                       im_v_rate_type = im_v_rate_type ).
          CATCH cx_exchange_rates INTO DATA(lx_sap).
            RAISE EXCEPTION TYPE zcx_cs02_currency
              EXPORTING
                textid   = zcx_cs02_currency=>no_rate
                previous = lx_sap
                mv_from  = im_v_from
                mv_to    = im_v_to
                mv_type  = im_v_rate_type
                mv_date  = im_v_date.
        ENDTRY.

      WHEN OTHERS.
        DATA(lv_rate) = get_own_rate( im_v_from      = im_v_from
                                      im_v_to        = im_v_to
                                      im_v_date      = im_v_date
                                      im_v_rate_type = im_v_rate_type ).
        IF lv_rate IS INITIAL.
          RAISE EXCEPTION TYPE zcx_cs02_currency
            EXPORTING
              textid  = zcx_cs02_currency=>no_rate
              mv_from = im_v_from
              mv_to   = im_v_to
              mv_type = im_v_rate_type
              mv_date = im_v_date.
        ENDIF.
        re_v_amount = im_v_amount * lv_rate.

    ENDCASE.

  ENDMETHOD.

  METHOD convert_sap.
    cl_exchange_rates=>convert_to_local_currency(
      EXPORTING date             = im_v_date
                foreign_amount   = im_v_amount
                foreign_currency = im_v_from
                local_currency   = im_v_to
                rate_type        = im_v_rate_type
      IMPORTING local_amount     = re_v_amount ).
  ENDMETHOD.

  METHOD get_own_rate.

    re_v_rate = get_direct_rate( im_v_from      = im_v_from
                                 im_v_to        = im_v_to
                                 im_v_date      = im_v_date
                                 im_v_rate_type = im_v_rate_type ).
    IF re_v_rate IS NOT INITIAL.
      RETURN.
    ENDIF.

    IF im_v_from <> gc_euro AND im_v_to <> gc_euro.
      DATA(lv_to_euro) = get_direct_rate( im_v_from      = im_v_from
                                          im_v_to        = gc_euro
                                          im_v_date      = im_v_date
                                          im_v_rate_type = im_v_rate_type ).
      DATA(lv_from_euro) = get_direct_rate( im_v_from      = gc_euro
                                            im_v_to        = im_v_to
                                            im_v_date      = im_v_date
                                            im_v_rate_type = im_v_rate_type ).
      IF lv_to_euro IS NOT INITIAL AND lv_from_euro IS NOT INITIAL.
        re_v_rate = lv_to_euro * lv_from_euro.
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD get_direct_rate.

    SELECT ukurs, ffact, tfact
      FROM zcs02_exch_rate
      WHERE kurst = @im_v_rate_type
        AND fcurr = @im_v_from
        AND tcurr = @im_v_to
        AND gdatu <= @im_v_date
      ORDER BY gdatu DESCENDING
      INTO TABLE @DATA(lt_rate)
      UP TO 1 ROWS.

    IF lt_rate IS NOT INITIAL.
      re_v_rate = lt_rate[ 1 ]-ukurs * lt_rate[ 1 ]-tfact / lt_rate[ 1 ]-ffact.
      RETURN.
    ENDIF.

    SELECT ukurs, ffact, tfact
      FROM zcs02_exch_rate
      WHERE kurst = @im_v_rate_type
        AND fcurr = @im_v_to
        AND tcurr = @im_v_from
        AND gdatu <= @im_v_date
      ORDER BY gdatu DESCENDING
      INTO TABLE @lt_rate
      UP TO 1 ROWS.

    IF lt_rate IS NOT INITIAL.
      re_v_rate = 1 / ( lt_rate[ 1 ]-ukurs * lt_rate[ 1 ]-tfact / lt_rate[ 1 ]-ffact ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
