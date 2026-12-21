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
ENDCLASS.

CLASS lhc_zr_cs02_imports IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.
  METHOD uebernehmen.

read ENTITIES OF zr_cs02_imports in LOCAL MODE
ENTITY ImportRow
all FIELDS WITH CORRESPONDING #( keys )
result data(rows).

LOOP at rows ASSIGNING FIELD-SYMBOL(<row>).

ENDLOOP.


  ENDMETHOD.

  METHOD verwerfen.

    MODIFY ENTITIES OF zr_cs02_imports IN LOCAL MODE
    ENTITY ImportRow
    UPDATE FIELDS ( IsProcessed )
    WITH VALUE #( FOR key IN keys
    ( %tky = key-%tky
    IsProcessed = abap_true ) ).

    READ ENTITIES OF zr_cs02_imports IN LOCAL MODE
    ENTITY ImportRow
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(rows).

    LOOP AT rows ASSIGNING FIELD-SYMBOL(<row>).
      zcl_cs02_logger=>log_info(
        |Import row { <row>-ImportID } discarded| ).
    ENDLOOP.

    result = VALUE #( FOR r IN rows
    ( %tky = r-%tky %param = r ) ).

  ENDMETHOD.

ENDCLASS.
