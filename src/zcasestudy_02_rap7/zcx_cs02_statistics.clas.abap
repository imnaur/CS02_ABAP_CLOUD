CLASS zcx_cs02_statistics DEFINITION PUBLIC INHERITING FROM cx_static_check FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_t100_message.
    INTERFACES if_t100_dyn_msg.

    CONSTANTS:
      BEGIN OF no_active_class,
        msgid TYPE symsgid VALUE 'ZCS02_IMPORT',
        msgno TYPE symsgno VALUE '021',
        attr1 TYPE scx_attrname VALUE 'MV_INTERFACE',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF no_active_class,
      BEGIN OF class_not_found,
        msgid TYPE symsgid VALUE 'ZCS02_IMPORT',
        msgno TYPE symsgno VALUE '022',
        attr1 TYPE scx_attrname VALUE 'MV_CLASS',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF class_not_found,
      BEGIN OF interface_missing,
        msgid TYPE symsgid VALUE 'ZCS02_IMPORT',
        msgno TYPE symsgno VALUE '023',
        attr1 TYPE scx_attrname VALUE 'MV_CLASS',
        attr2 TYPE scx_attrname VALUE 'MV_INTERFACE',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF interface_missing.

    DATA mv_class     TYPE zcst2_class_name_limitation READ-ONLY.
    DATA mv_interface TYPE zcst2_class_name_limitation READ-ONLY.

    METHODS constructor ##ADT_SUPPRESS_GENERATION
      IMPORTING textid       LIKE if_t100_message=>t100key OPTIONAL
                previous     LIKE previous OPTIONAL
                mv_class     TYPE zcst2_class_name_limitation OPTIONAL
                mv_interface TYPE zcst2_class_name_limitation OPTIONAL.
ENDCLASS.

CLASS zcx_cs02_statistics IMPLEMENTATION.

  METHOD constructor ##ADT_SUPPRESS_GENERATION.

    super->constructor( previous = previous ).
    me->mv_class     = mv_class.
    me->mv_interface = mv_interface.
    CLEAR me->textid.

    IF textid IS INITIAL.
      if_t100_message~t100key = if_t100_message=>default_textid.
    ELSE.
      if_t100_message~t100key = textid.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
