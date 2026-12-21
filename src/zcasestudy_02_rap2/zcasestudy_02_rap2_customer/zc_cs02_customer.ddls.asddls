@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Customer Management - Projection'
@Metadata.allowExtensions: true

define root view entity ZC_CS02_CUSTOMER
  provider contract transactional_query
  as projection on ZI_CS02_CUSTOMER
{
  key CustomerId,
      Salutation,
      LastName,
      FirstName,
      CompanyName,

      // Hauptadresse
      Street,
      Postcode,
      City,
      Country,

      // Favoriten  
      Phone,
      Email,
      Fax,

      AccLock,
      Url,

      // Umsatz
      @Semantics.amount.currencyCode: 'Currency'
      SalesVolume,
      Currency,

      // Zielwährung
      @Semantics.amount.currencyCode: 'CurrencyTarget'
      SalesVolumeTarget,
      CurrencyTarget,
      ChangeRateDate,

      // Sprache
      @Consumption.valueHelpDefinition: [{
        entity: {
          name: 'I_Language',
          element: 'Language'
        }
      }]
      Language,

      Weblogin,
      Memo,

      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_CS02_CUST_ORDER_COUNT'
      @EndUserText.label: 'Number of Orders'
      virtual OrderCount : abap.int4,

      // Verwaltungsfelder
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt,
      // Kompositionen
      _Addresses : redirected to composition child ZC_CS02_ADDRESS,
      _Contacts  : redirected to composition child ZC_CS02_CONTACT,
      _Orders    : redirected to composition child ZC_CS02_CUSTORDERS
}
