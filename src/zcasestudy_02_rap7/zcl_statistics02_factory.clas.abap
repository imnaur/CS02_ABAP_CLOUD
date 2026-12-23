CLASS zcl_statistics02_factory DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

    CONSTANTS gc_interface TYPE zcst2_class_name_limitation VALUE zif_cs02_constants=>gc_statistics_interface.

    "! Liest die aktive Klasse aus ZCS02_STATISTIC, prüft sie und erzeugt sie
    CLASS-METHODS get_instance
      RETURNING VALUE(re_o_statistics) TYPE REF TO zif_statistics02
      RAISING   zcx_cs02_statistics.

    "! RTTI-Prüfung: existiert die Klasse und implementiert sie das Interface?
    CLASS-METHODS check_class
      IMPORTING im_v_class     TYPE zcst2_class_name_limitation
                im_v_interface TYPE zcst2_class_name_limitation
      RAISING   zcx_cs02_statistics.

ENDCLASS.

CLASS zcl_statistics02_factory IMPLEMENTATION.

  METHOD get_instance.

    SELECT SINGLE class_name
      FROM zcs02_statistic
      WHERE interface_name = @gc_interface
        AND is_active      = @abap_true
      INTO @DATA(lv_class).
    IF sy-subrc <> 0.
      RAISE EXCEPTION NEW zcx_cs02_statistics( textid       = zcx_cs02_statistics=>no_active_class
                                               mv_interface = gc_interface ).
    ENDIF.

    lv_class = to_upper( condense( lv_class ) ).
    check_class( im_v_class = lv_class
                 im_v_interface = gc_interface ).

    TRY.
        CREATE OBJECT re_o_statistics TYPE (lv_class).
      CATCH cx_sy_create_object_error INTO DATA(lx_create).
        RAISE EXCEPTION NEW zcx_cs02_statistics( textid   = zcx_cs02_statistics=>class_not_found
                                                 mv_class = lv_class
                                                 previous = lx_create ).
    ENDTRY.

  ENDMETHOD.

  METHOD check_class.

    DATA lo_type TYPE REF TO cl_abap_typedescr.

    cl_abap_typedescr=>describe_by_name(
      EXPORTING  p_name         = im_v_class
      RECEIVING  p_descr_ref    = lo_type
      EXCEPTIONS type_not_found = 1
                 OTHERS         = 2 ).
    IF sy-subrc <> 0 OR lo_type->kind <> cl_abap_typedescr=>kind_class.
      RAISE EXCEPTION NEW zcx_cs02_statistics( textid   = zcx_cs02_statistics=>class_not_found
                                               mv_class = im_v_class ).
    ENDIF.

    DATA(lo_class) = CAST cl_abap_classdescr( lo_type ).
    IF NOT line_exists( lo_class->interfaces[ name = im_v_interface ] ).
      RAISE EXCEPTION NEW zcx_cs02_statistics( textid       = zcx_cs02_statistics=>interface_missing
                                               mv_class     = im_v_class
                                               mv_interface = im_v_interface ).
    ENDIF.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.

    TRY.
        DATA(lo_stat) = get_instance( ).
        out->write( |Klasse: { cl_abap_classdescr=>get_class_name( lo_stat ) }| ).
        out->write( |AverageSales 000001: { lo_stat->average_sales( '000001' ) }| ).
        out->write( |MaxSales     000001: { lo_stat->max_sales( '000001' ) }| ).
        out->write( |DaySales           : { lo_stat->day_sales( ) }| ).
      CATCH zcx_cs02_statistics INTO DATA(lx_stat).
        out->write( |Fehler: { lx_stat->get_text( ) }| ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
