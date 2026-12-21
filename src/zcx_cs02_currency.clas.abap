CLASS zcx_cs02_currency DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_t100_message.
    INTERFACES if_t100_dyn_msg.

    CONSTANTS:
      BEGIN OF no_rate,
        msgid TYPE symsgid VALUE 'ZCS02_IMPORT',
        msgno TYPE symsgno VALUE '015',
        attr1 TYPE scx_attrname VALUE 'MV_FROM',
        attr2 TYPE scx_attrname VALUE 'MV_TO',
        attr3 TYPE scx_attrname VALUE 'MV_TYPE',
        attr4 TYPE scx_attrname VALUE 'MV_DATE',
      END OF no_rate.

    DATA mv_from TYPE waers       READ-ONLY.
    DATA mv_to   TYPE waers       READ-ONLY.
    DATA mv_type TYPE zcst2_kurst READ-ONLY.
    DATA mv_date TYPE d           READ-ONLY.

    METHODS constructor ##ADT_SUPPRESS_GENERATION
      IMPORTING
        textid   LIKE if_t100_message=>t100key  OPTIONAL
        previous LIKE previous                  OPTIONAL
        mv_from  TYPE waers                     OPTIONAL
        mv_to    TYPE waers                     OPTIONAL
        mv_type  TYPE zcst2_kurst               OPTIONAL
        mv_date  TYPE d                         OPTIONAL.

ENDCLASS.

CLASS zcx_cs02_currency IMPLEMENTATION.

  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    super->constructor( previous = previous ).

    me->mv_from = mv_from.
    me->mv_to   = mv_to.
    me->mv_type = mv_type.
    me->mv_date = mv_date.

    CLEAR me->textid.
    IF textid IS INITIAL.
      if_t100_message~t100key = no_rate.
    ELSE.
      if_t100_message~t100key = textid.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
