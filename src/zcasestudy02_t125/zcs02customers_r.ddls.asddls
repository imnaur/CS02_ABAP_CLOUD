@AbapCatalog:{
viewEnhancementCategory: [#PROJECTION_LIST]}
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Customer Interface View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZCS02CUSTOMERS_R
  as select from zcs02_customers

  // Hauptadresse
  association [0..1] to zcs02_address as _MainAddress on  $projection.CustomerId = _MainAddress.customer_id
                                                      and _MainAddress.is_main   = 'X'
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



      acc_lock              as AccLock,
      url                   as Url,
      // Umsatz und Währung
      @Semantics.amount.currencyCode: 'Currency'
      sales_volume          as SalesVolume,

      @Semantics.amount.currencyCode: 'CurrencyTarget'
      sales_volume_target   as SalesVolumeTarget,
      change_rate_date      as ChangeRateDate,
      currency              as Currency,
      currency_target       as CurrencyTarget,
      language              as Language,
      weblogin              as Weblogin,

      memo                  as Memo,
      created_by            as CreatedBy,
      created_at            as CreatedAt,
      last_changed_by       as LastChangedBy,
      last_changed_at       as LastChangedAt,
      local_last_changed_at as LocalLastChangedAt
}
