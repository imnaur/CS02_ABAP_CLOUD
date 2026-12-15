CLASS zcx_cs02_import DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    DATA: mv_value TYPE string READ-ONLY,
          mv_field TYPE STRing READ-ONLY.

    INTERFACES if_t100_message .

    CONSTANTS:
      BEGIN OF value_too_long,
        msgid TYPE symsgid VALUE 'ZCS02_IMPORT',
        msgno TYPE symsgno VALUE '001',
        attr1 TYPE scx_attrname VALUE 'MV_VALUE',
        attr2 TYPE scx_attrname VALUE 'MV_FIELD',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF value_too_long.

    CONSTANTS:
      BEGIN OF invalid_email,
        msgid TYPE symsgid VALUE 'ZCS02_IMPORT',
        msgno TYPE symsgno VALUE '002',
        attr1 TYPE scx_attrname VALUE 'MV_VALUE',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',

      END OF invalid_email.

    CONSTANTS:
      BEGIN OF unknown_contact_type,
        msgid TYPE symsgid VALUE 'ZCS02_IMPORT',
        msgno TYPE symsgno VALUE '003',
        attr1 TYPE scx_attrname VALUE 'MV_VALUE',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',

      END OF unknown_contact_type.


    CONSTANTS:
      BEGIN OF wrong_info_count,
        msgid TYPE symsgid VALUE 'ZCS02_IMPORT',
        msgno TYPE symsgno VALUE '004',
        attr1 TYPE scx_attrname VALUE 'MV_VALUE',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',

      END OF wrong_info_count.


    CONSTANTS:
      BEGIN OF mandatory_field_empty,
        msgid TYPE symsgid VALUE 'ZCS02_IMPORT',
        msgno TYPE symsgno VALUE '005',
        attr1 TYPE scx_attrname VALUE 'MV_FIELD',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',

      END OF mandatory_field_empty.


    CONSTANTS:
      BEGIN OF invalid_contact_value,
        msgid TYPE symsgid VALUE 'ZCS02_IMPORT',
        msgno TYPE symsgno VALUE '009',
        attr1 TYPE scx_attrname VALUE 'MV_VALUE',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',

      END OF invalid_contact_value.


    INTERFACES if_t100_dyn_msg .


    METHODS constructor
      IMPORTING
        textid   LIKE if_t100_message=>t100key OPTIONAL
        previous LIKE previous OPTIONAL
        mv_value TYPE string OPTIONAL
        mv_field TYPE string OPTIONAL.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcx_cs02_import IMPLEMENTATION.


  METHOD constructor ##ADT_SUPPRESS_GENERATION.

    super->constructor( previous = previous ).

    me->mv_value = mv_value.
    me->mv_field = mv_field.

    CLEAR me->textid.
    IF textid IS INITIAL.
      if_t100_message~t100key = if_t100_message=>default_textid.
    ELSE.
      if_t100_message~t100key = textid.
    ENDIF.

  ENDMETHOD.
ENDCLASS.
