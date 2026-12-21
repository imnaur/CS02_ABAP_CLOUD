@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Client settings - Projection'
@Metadata.allowExtensions: true
define root view entity ZC_CS02_SETTINGS
  provider contract transactional_query
  as projection on ZR_CS02_SETTINGS
{
  key SettingsId,
      EmailRegex,
      EmailCheckActive,

      @Consumption.valueHelpDefinition: [{ entity: { name: 'I_Language', element: 'Language' } }]
      DefaultLanguage,

      @Consumption.valueHelpDefinition: [{ entity: { name: 'I_Country', element: 'Country' } }]
      DefaultCountry,

      @Semantics.amount.currencyCode: 'VipCurrency'
      VipLimit,
      VipCurrency,
      FyStartMonth,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt
}
