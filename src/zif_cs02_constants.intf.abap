INTERFACE zif_cs02_constants PUBLIC.

  CONSTANTS:
    BEGIN OF gc_order_status,
      unpaid    TYPE zcst2_status VALUE 'BO',   " Bestellung nicht bezahlt
      paid      TYPE zcst2_status VALUE 'BB',   " Bestellung bezahlt
      delivered TYPE zcst2_status VALUE 'BA',   " Bestellung ausgeliefert
      new       TYPE zcst2_status VALUE 'BN',   " Bestellung neu
      cancelled TYPE zcst2_status VALUE 'ST',   " Bestellung storniert
    END OF gc_order_status.

  CONSTANTS:
    BEGIN OF gc_contact_type,
      email TYPE zcst2_contact_type VALUE 'E',
      phone TYPE zcst2_contact_type VALUE 'T',
      fax   TYPE zcst2_contact_type VALUE 'F',
    END OF gc_contact_type.

  CONSTANTS gc_msgid TYPE symsgid VALUE 'ZCS02_IMPORT'.

  CONSTANTS gc_statistics_interface TYPE string VALUE 'ZIF_STATISTICS02'.

  CONSTANTS:
    BEGIN OF gc_auth,
      statistics_object TYPE c LENGTH 10 VALUE 'ZCS2STAT',
      actvt_execute     TYPE c LENGTH 2  VALUE '16',
    END OF gc_auth.

  CONSTANTS:
      BEGIN OF gc_source,
        import TYPE zcst2_source VALUE 'I',
        manual TYPE zcst2_source VALUE 'M',
      END OF gc_source.

ENDINTERFACE.
