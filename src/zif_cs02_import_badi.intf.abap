INTERFACE zif_cs02_import_badi PUBLIC .

INTERFACES if_badi_interface.

  TYPES gty_t_ids TYPE STANDARD TABLE OF sysuuid_x16 WITH EMPTY KEY.

  METHODS after_import
    IMPORTING
      im_v_new_addresses TYPE i
      im_v_duplicates    TYPE i
      im_t_error_ids     TYPE gty_t_ids.

ENDINTERFACE.
