@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Orders Interface View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ]  } */
define view entity ZCS02CUST_ORDERS_R

  as select from zcs02_custorders
  // Zugehöriger Kunde
  association        to parent ZI_CS02_CUSTOMER as _Customer   on  $projection.CustomerId = _Customer.CustomerId

  // Bestellpositionen
  composition [0..*] of ZCS02ORDERITEMS_R       as _Items

  // Status Text und Beschriftung

  association [0..1] to ZCS02_STATUSTEXT_R      as _StatusText on  $projection.Status   = _StatusText.Status
                                                               and _StatusText.Language = $session.system_language

{
  key order_id              as OrderId,
  key customer_id           as CustomerId,

      // Bestelldaten
      order_date            as OrderDate,

      // Betrag und Währung
      @Semantics.amount.currencyCode: 'Currency'
      order_total           as OrderTotal,

      currency              as Currency,
      discount              as Discount,
      info                  as Info,
      status                as Status,
      _StatusText.Text as StatusText,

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

      // Parent-Assoziation
      _Customer,
      _Items,
      
      @UI.hidden: true
      case status
      when 'BN' then 0
      when 'BO' then 2
      when 'BB' then 3
      when 'BA' then 5
      when 'ST' then 1
      else 0
      end                   as StatusCriticality

}
