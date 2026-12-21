@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Client settings'
@Metadata.allowExtensions: true
define root view entity ZR_CS02_SETTINGS
  as select from zcs02_settings
{
  key settings_id           as SettingsId,
      email_regex           as EmailRegex,
      email_check_active    as EmailCheckActive,
      default_language      as DefaultLanguage,
      default_country       as DefaultCountry,
      fy_start_month        as FyStartMonth,

      @Semantics.amount.currencyCode: 'VipCurrency'
      vip_limit             as VipLimit,
      vip_currency          as VipCurrency,

      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.lastChangedBy: true
      last_changed_by       as LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt
}
