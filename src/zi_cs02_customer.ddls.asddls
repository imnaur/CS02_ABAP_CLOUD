@EndUserText.label: 'Customer Root Interface View'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true

define root view entity ZI_CS02_CUSTOMER
  as select from zcs02_customers

  // Zugehörige Kontakte
  composition [0..*] of ZI_CS02_CONTACT as _Contacts
  
   // Zugehörige Adressen
  composition [0..*] of ZI_CS02_ADDRESS as _Addresses

{
  key customer_id as CustomerId,

      salutation as Salutation,
      last_name as LastName,
      first_name as FirstName,
      company_name as CompanyName,
      acc_lock as AccLock,
      url as Url,

      // Umsatz und Währung
      @Semantics.amount.currencyCode: 'Currency'
      sales_volume as SalesVolume,

      currency as Currency,

      // Umsatz in Zielwährung
      @Semantics.amount.currencyCode: 'CurrencyTarget'
      sales_volume_target as SalesVolumeTarget,

      currency_target as CurrencyTarget,

      change_rate_date as ChangeRateDate,
      language as Language,
      weblogin as Weblogin,
      memo as Memo,

      // Verwaltungsfelder
      @Semantics.user.createdBy: true
      created_by as CreatedBy,

      @Semantics.systemDateTime.createdAt: true
      created_at as CreatedAt,

      @Semantics.user.lastChangedBy: true
      last_changed_by as LastChangedBy,

      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at as LastChangedAt,

     @Semantics.systemDateTime.localInstanceLastChangedAt: true
local_last_changed_at as LocalLastChangedAt,

// Komposition
_Contacts,
_Addresses
}
