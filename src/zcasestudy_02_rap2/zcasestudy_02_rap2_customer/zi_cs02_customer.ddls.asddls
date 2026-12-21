@EndUserText.label: 'Customer Root Interface View'
@AccessControl.authorizationCheck: #CHECK
@Metadata.ignorePropagatedAnnotations: true

/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ]  } */
define root view entity ZI_CS02_CUSTOMER
  as select from zcs02_customers

  // Zugehörige Kontakte
  composition [0..*] of ZI_CS02_CONTACT    as _Contacts

  // Zugehörige Adressen
  composition [0..*] of ZI_CS02_ADDRESS    as _Addresses

  // Zugehörige Bestellungen
  composition [0..*] of ZCS02CUST_ORDERS_R as _Orders
  

  //Hauptadresse
  association [0..1] to zcs02_address      as _MainAddress on  $projection.CustomerId = _MainAddress.customer_id
                                                           and _MainAddress.is_main   = 'X'

  //Favorisierte Telefonnummer
  association [0..1] to zcs02_contact      as _Phone       on  $projection.CustomerId = _Phone.customer_id
                                                           and _Phone.contact_type    = 'T'
                                                           and _Phone.is_favorite     = 'X'

  // Favorisierte E-Mail
  association [0..1] to zcs02_contact      as _Email       on  $projection.CustomerId = _Email.customer_id
                                                           and _Email.contact_type    = 'E'
                                                           and _Email.is_favorite     = 'X'

  // Favorisierte Faxnummer
  association [0..1] to zcs02_contact      as _Fax         on  $projection.CustomerId = _Fax.customer_id
                                                           and _Fax.contact_type      = 'F'
                                                           and _Fax.is_favorite       = 'X'


{
  key customer_id           as CustomerId,

      salutation            as Salutation,
      last_name             as LastName,
      first_name            as FirstName,
      company_name          as CompanyName,

      // Hauptadresse
      _MainAddress.street   as Street,
      _MainAddress.postcode as Postcode,
      _MainAddress.city     as City,
      _MainAddress.country  as Country,

      // Favorisierte Kontaktdaten
      _Phone.contact_value  as Phone,
      _Email.contact_value  as Email,
      _Fax.contact_value    as Fax,


      acc_lock              as AccLock,
      url                   as Url,

      // Umsatz und Währung
      @Semantics.amount.currencyCode: 'Currency'
      sales_volume          as SalesVolume,

      currency              as Currency,

      // Umsatz in Zielwährung
      @Semantics.amount.currencyCode: 'CurrencyTarget'
      sales_volume_target   as SalesVolumeTarget,

      currency_target       as CurrencyTarget,

      change_rate_date      as ChangeRateDate,
      language              as Language,
      weblogin              as Weblogin,
      memo                  as Memo,

      // Verwaltungsfelder
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,

      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,

      @Semantics.user.lastChangedBy: true
      last_changed_by       as LastChangedBy,

      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,

      // Komposition
      _Contacts,
      _Addresses,
      _Orders

}
