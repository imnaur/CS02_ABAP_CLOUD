CLASS lhc_contact DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS SetSource FOR DETERMINE ON MODIFY
       keys FOR Contact~SetSource.
    METHODS SetFavorite FOR DETERMINE ON MODIFY
       keys FOR Contact~SetFavorite.
    METHODS validateEmail FOR VALIDATE ON SAVE
       keys FOR Contact~validateEmail.

ENDCLASS.

CLASS lhc_contact IMPLEMENTATION.

  METHOD SetSource.

    " Herkunft manuell setzen
    MODIFY ENTITIES OF zi_cs02_customer IN LOCAL MODE
      ENTITY Contact
        UPDATE FIELDS ( Source )
        WITH VALUE #( FOR ls_key IN keys
                      ( %tky   = ls_key-%tky
                        Source = zcl_cs02_customer_import=>gc_source-manual ) ).

  ENDMETHOD.

  METHOD SetFavorite.

    " Geänderte Kontakte lesen
    READ ENTITIES OF zi_cs02_customer IN LOCAL MODE
      ENTITY Contact
      FIELDS ( CustomerId ContactType IsFavorite LastChangedAt )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_contacts).

    " Nur Favoriten berücksichtigen
    DELETE lt_contacts WHERE IsFavorite = abap_false.

    " Einen Favoriten pro Kontaktart bestimmen
    SORT lt_contacts BY CustomerId
                        %is_draft
                        ContactType
                        LastChangedAt DESCENDING
                        ContactId DESCENDING.

    DELETE ADJACENT DUPLICATES FROM lt_contacts
      COMPARING CustomerId %is_draft ContactType.

    LOOP AT lt_contacts INTO DATA(ls_contact).

      " Kontakte des Kunden lesen
      READ ENTITIES OF zi_cs02_customer IN LOCAL MODE
        ENTITY Customer BY \_Contacts
        FIELDS ( ContactType IsFavorite )
        WITH VALUE #( (
          CustomerId = ls_contact-CustomerId
          %is_draft  = ls_contact-%is_draft
        ) )
        RESULT DATA(lt_customer_contacts).

      " Andere Favoriten zurücksetzen
      MODIFY ENTITIES OF zi_cs02_customer IN LOCAL MODE
        ENTITY Contact
        UPDATE FIELDS ( IsFavorite )
        WITH VALUE #(
          FOR ls_old IN lt_customer_contacts
          WHERE ( ContactType = ls_contact-ContactType
                  AND IsFavorite = abap_true
                  AND ContactId <> ls_contact-ContactId )
          ( %tky       = ls_old-%tky
            IsFavorite = abap_false )
        ).

    ENDLOOP.

  ENDMETHOD.

  METHOD validateEmail.

    READ ENTITIES OF zi_cs02_customer IN LOCAL MODE
    ENTITY Contact
    FIELDS ( ContactType ContactValue )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_contacts).

    LOOP AT lt_contacts INTO DATA(ls_contacts).
      IF ls_contacts-ContactValue IS INITIAL.
        CONTINUE.
      ENDIF.

      CASE ls_contacts-ContactType.
        WHEN 'E'.
          IF zcl_cs02_validator=>is_valid_email( ls_contacts-ContactValue ) = abap_false.
            APPEND VALUE #( %tky = ls_contacts-%tky ) TO failed-contact.
            APPEND VALUE #(
                        %tky                  = ls_contacts-%tky
                        %msg                  = new_message_with_text(
                                                  severity = if_abap_behv_message=>severity-error
                                                  text     = |Email address isn't correct: { ls_contacts-ContactValue }| )
                        %element-ContactValue = if_abap_behv=>mk-on
                      ) TO reported-contact.

          ENDIF.
      ENDCASE.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_address DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS SetSource FOR DETERMINE ON MODIFY
       keys FOR Address~SetSource.
    METHODS SetMainAddress FOR DETERMINE ON MODIFY
       keys FOR Address~SetMainAddress.
    METHODS SetCity FOR DETERMINE ON MODIFY
       keys FOR Address~SetCity.
    METHODS ValidatePostcode FOR VALIDATE ON SAVE
       keys FOR Address~ValidatePostcode.

ENDCLASS.

CLASS lhc_address IMPLEMENTATION.

  METHOD SetSource.
    " Herkunft manuell setzen
    MODIFY ENTITIES OF zi_cs02_customer IN LOCAL MODE
      ENTITY Address
        UPDATE FIELDS ( Source )
        WITH VALUE #( FOR ls_key IN keys
                      ( %tky   = ls_key-%tky
                        Source = zcl_cs02_customer_import=>gc_source-manual ) ).
  ENDMETHOD.

  METHOD SetMainAddress.

    " Geänderte Adressen lesen
    READ ENTITIES OF zi_cs02_customer IN LOCAL MODE
      ENTITY Address
      FIELDS ( CustomerId IsMain LastChangedAt )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_addresses).

    " Nur Hauptadressen berücksichtigen
    DELETE lt_addresses WHERE IsMain = abap_false.

    " Eine Hauptadresse pro Kunde bestimmen
    SORT lt_addresses BY CustomerId
                         %is_draft
                         LastChangedAt DESCENDING
                         AddressId DESCENDING.

    DELETE ADJACENT DUPLICATES FROM lt_addresses
      COMPARING CustomerId %is_draft.

    LOOP AT lt_addresses INTO DATA(ls_address).

      " Adressen des Kunden lesen
      READ ENTITIES OF zi_cs02_customer IN LOCAL MODE
        ENTITY Customer BY \_Addresses
        FIELDS ( IsMain )
        WITH VALUE #( (
          CustomerId = ls_address-CustomerId
          %is_draft  = ls_address-%is_draft
        ) )
        RESULT DATA(lt_customer_addresses).

      " Andere Hauptadressen zurücksetzen
      MODIFY ENTITIES OF zi_cs02_customer IN LOCAL MODE
        ENTITY Address
        UPDATE FIELDS ( IsMain )
        WITH VALUE #(
          FOR ls_old IN lt_customer_addresses
          WHERE ( IsMain = abap_true
                  AND AddressId <> ls_address-AddressId )
          ( %tky   = ls_old-%tky
            IsMain = abap_false )
        ).

    ENDLOOP.

  ENDMETHOD.

  METHOD SetCity.

    " Geänderte Adressen lesen
    READ ENTITIES OF zi_cs02_customer IN LOCAL MODE
      ENTITY Address
      FIELDS ( Country Postcode City )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_addresses).

    " Unvollständige Adressen überspringen
    DELETE lt_addresses WHERE Country IS INITIAL
                           OR Postcode IS INITIAL.

    CHECK lt_addresses IS NOT INITIAL.

    " Passende Orte ermitteln
    SELECT country, postcode, city
      FROM zcs02_postcode
      FOR ALL ENTRIES IN @lt_addresses
      WHERE country  = @lt_addresses-Country
        AND postcode = @lt_addresses-Postcode
      INTO TABLE @DATA(lt_postcodes).

    DATA lt_update TYPE TABLE FOR UPDATE zi_cs02_address.

    LOOP AT lt_addresses INTO DATA(ls_address).

      " Orte zur PLZ sammeln
      DATA(lt_cities) = VALUE string_table(
        FOR ls_postcode IN lt_postcodes
        WHERE ( country  = ls_address-Country
                AND postcode = ls_address-Postcode )
        ( CONV string( ls_postcode-city ) )
      ).

      " Eindeutigen Ort übernehmen
      IF lines( lt_cities ) = 1.

        DATA(lv_city) = lt_cities[ 1 ].

        IF ls_address-City <> lv_city.

          APPEND VALUE #(
            %tky = ls_address-%tky
            City = lv_city
          ) TO lt_update.

        ENDIF.

        " Ungültigen Ort zurücksetzen
      ELSEIF lines( lt_cities ) > 1
        AND ls_address-City IS NOT INITIAL
        AND NOT line_exists(
          lt_cities[ table_line = ls_address-City ] ).

        APPEND VALUE #(
          %tky = ls_address-%tky
          City = VALUE #( )
        ) TO lt_update.

      ENDIF.

    ENDLOOP.

    " Ort aktualisieren
    IF lt_update IS NOT INITIAL.

      MODIFY ENTITIES OF zi_cs02_customer IN LOCAL MODE
        ENTITY Address
        UPDATE FIELDS ( City )
        WITH lt_update.

    ENDIF.
  ENDMETHOD.

  METHOD ValidatePostcode.

    " Geänderte Adressen lesen
    READ ENTITIES OF zi_cs02_customer IN LOCAL MODE
      ENTITY Address
      FIELDS ( Country Postcode City )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_addresses).

    " Kundenbezug ermitteln
    READ ENTITIES OF zi_cs02_customer IN LOCAL MODE
      ENTITY Address BY \_Customer
      FROM CORRESPONDING #( keys )
      LINK DATA(lt_customer_links).

    LOOP AT lt_addresses INTO DATA(ls_address).

      " Alte Meldungen zurücksetzen
      APPEND VALUE #(
        %tky        = ls_address-%tky
        %state_area = 'VALIDATE_POSTCODE'
      ) TO reported-address.

      " Nur vollständige deutsche Adressen prüfen
      IF ls_address-Country <> 'DE'
        OR ls_address-Postcode IS INITIAL
        OR ls_address-City IS INITIAL.

        CONTINUE.

      ENDIF.

      " Lokale PLZ-Tabelle prüfen
      SELECT SINGLE @abap_true
        FROM zcs02_postcode
        WHERE country  = @ls_address-Country
          AND postcode = @ls_address-Postcode
          AND city     = @ls_address-City
        INTO @DATA(lv_found).

      IF sy-subrc = 0 AND lv_found = abap_true.
        CONTINUE.
      ENDIF.

      " Unbekannte Kombination prüfen
      DATA(lv_status) =
        zcl_cs02_postcode_service=>check_postcode(
          im_v_postcode = CONV string( ls_address-Postcode )
          im_v_city     = CONV string( ls_address-City ) ).

      IF lv_status = 'VALID'.
        CONTINUE.
      ENDIF.

      " Fehlermeldung bestimmen
      DATA(lv_message) = COND string(
        WHEN lv_status = 'INVALID'
        THEN |Ungültige PLZ-Ort-Kombination: { ls_address-Postcode } { ls_address-City }|
        ELSE |PLZ-Prüfung derzeit nicht möglich.|
      ).

      " Speichern verhindern
      APPEND VALUE #(
        %tky = ls_address-%tky
      ) TO failed-address.

      " Fehlermeldung ausgeben
      APPEND VALUE #(
        %tky        = ls_address-%tky
        %state_area = 'VALIDATE_POSTCODE'
        %path-Customer-%tky = VALUE #(
          lt_customer_links[
            source-%tky = ls_address-%tky
          ]-target-%tky OPTIONAL )
        %msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text     = lv_message )
        %element-Postcode = if_abap_behv=>mk-on
        %element-City     = if_abap_behv=>mk-on
      ) TO reported-address.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_Customer DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      keys REQUEST requested_authorizations FOR Customer RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      REQUEST requested_authorizations FOR Customer RESULT result.
    METHODS calcSalesVolumeTarget FOR DETERMINE ON SAVE
       keys FOR Customer~calcSalesVolumeTarget.
    METHODS setVip FOR DETERMINE ON MODIFY
       keys FOR Customer~setVip.



ENDCLASS.

CLASS lhc_Customer IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD calcSalesVolumeTarget.

    READ ENTITIES OF zi_cs02_customer IN LOCAL MODE
      ENTITY Customer FIELDS ( SalesVolume Currency CurrencyTarget )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_customers).

    DATA lt_update TYPE TABLE FOR UPDATE zi_cs02_customer\\Customer.
    DATA(lv_today) = cl_abap_context_info=>get_system_date( ).

    LOOP AT lt_customers INTO DATA(ls_customer).

      IF ls_customer-Currency IS INITIAL OR ls_customer-CurrencyTarget IS INITIAL.
        CONTINUE.
      ENDIF.

      TRY.
          APPEND VALUE #( %tky              = ls_customer-%tky
                          SalesVolumeTarget = zcl_cs02_currency_converter=>convert(
                                                im_v_amount = ls_customer-SalesVolume
                                                im_v_from   = ls_customer-Currency
                                                im_v_to     = ls_customer-CurrencyTarget
                                                im_v_date   = lv_today )
                          ChangeRateDate    = lv_today ) TO lt_update.

        CATCH zcx_cs02_currency.

          APPEND VALUE #( %tky              = ls_customer-%tky
                          SalesVolumeTarget = 0
                          ChangeRateDate    = '00000000' ) TO lt_update.
          APPEND VALUE #( %tky = ls_customer-%tky
                          %msg = new_message( id       = 'ZCS02_IMPORT'
                                              number   = '015'
                                              severity = if_abap_behv_message=>severity-warning
                                              v1       = ls_customer-Currency
                                              v2       = ls_customer-CurrencyTarget
                                              v3       = zcl_cs02_currency_converter=>gc_rate_type_ecb
                                              v4       = lv_today )
                          %element-SalesVolumeTarget = if_abap_behv=>mk-on ) TO reported-customer.
      ENDTRY.

    ENDLOOP.

    MODIFY ENTITIES OF zi_cs02_customer IN LOCAL MODE
      ENTITY Customer UPDATE FIELDS ( SalesVolumeTarget ChangeRateDate )
      WITH lt_update.

  ENDMETHOD.

  METHOD setVip.
    READ ENTITIES OF zi_cs02_customer IN LOCAL MODE
    ENTITY Customer
    FIELDS ( SalesVolume ) WITH  CORRESPONDING #( keys )
    RESULT DATA(customers).

    SELECT SINGLE FROM zcs02_settings
    FIELDS vip_limit
    WHERE vip_limit > 0
    INTO @DATA(vip_limit).

    IF sy-subrc <> 0.
      vip_limit = 10000.
    ENDIF.

    MODIFY ENTITIES OF zi_cs02_customer IN LOCAL MODE
    ENTITY Customer
    UPDATE FIELDS ( zzvip )
    WITH  VALUE #( FOR c IN customers
    ( %tky = c-%tky  zzvip = COND #( WHEN c-SalesVolume >= vip_limit THEN abap_true ELSE abap_false ) ) ).


  ENDMETHOD.

ENDCLASS.


CLASS lsc_zi_cs02_customer DEFINITION
  INHERITING FROM cl_abap_behavior_saver_failed.

  PROTECTED SECTION.

    METHODS adjust_numbers REDEFINITION.
    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zi_cs02_customer IMPLEMENTATION.

  METHOD adjust_numbers.

    LOOP AT mapped-customer ASSIGNING FIELD-SYMBOL(<ls_customer>).

      TRY.

          " Neue Kundennummer beim Speichern erzeugen
          <ls_customer>-%key-CustomerId =
            zcl_cs02_number_generator=>get_customer_number( ).

        CATCH cx_number_ranges INTO DATA(lx_error).

          " Fehler bei der Nummernvergabe
          APPEND VALUE #(
            %pid = <ls_customer>-%pre-%pid
          ) TO failed-customer.

          " Fehlermeldung zurückgeben
          APPEND VALUE #(
            %pid = <ls_customer>-%pre-%pid
            %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text     = lx_error->get_text( ) )
          ) TO reported-customer.

          RETURN.

      ENDTRY.

    ENDLOOP.

  ENDMETHOD.

  METHOD save_modified.

    " Kundenanlage protokollieren
    LOOP AT create-customer INTO DATA(ls_customer).

      zcl_cs02_logger=>log_info(
        im_v_message = |Kunde { ls_customer-CustomerId } wurde angelegt.|
      ).

    ENDLOOP.


    DATA lt_postcodes TYPE STANDARD TABLE OF zcs02_postcode
                      WITH EMPTY KEY.

    " Neue Adressen übernehmen
    lt_postcodes = CORRESPONDING #( create-address ).

    " Geänderte Adressen ergänzen
    lt_postcodes = CORRESPONDING #(
      BASE ( lt_postcodes )
      update-address ).

    " Unvollständige Einträge entfernen
    DELETE lt_postcodes WHERE country IS INITIAL
                           OR postcode IS INITIAL
                           OR city IS INITIAL.

    CHECK lt_postcodes IS NOT INITIAL.

    " PLZ-Daten speichern
    INSERT zcs02_postcode FROM TABLE @lt_postcodes
      ACCEPTING DUPLICATE KEYS.


  ENDMETHOD.

ENDCLASS.
