@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Order Items Interface View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZCS02ORDERITEMS_R
  as select from zcs02_orderitems

  // Zugehörige Bestellung
  association to parent ZCS02CUST_ORDERS_R as _Order on  $projection.OrderId    = _Order.OrderId
                                                     and $projection.CustomerId = _Order.CustomerId


// Sperr- und Berechtigungsprüffung
association [1..1] to ZI_CS02_CUSTOMER as _Customer
on $projection.CustomerId = _Customer.CustomerId

{
  key order_id              as OrderId,
  key order_item            as OrderItem,
      customer_id           as CustomerId,
      // Artikeldaten
      item_id               as ItemId,
      item_description      as ItemDescription,

      // Menge und Einheit
      @Semantics.quantity.unitOfMeasure: 'Unit'
      quantity              as Quantity,

      unit                  as Unit,
      // Einzelpreis und Währung
      @Semantics.amount.currencyCode: 'Currency'
      price                 as Price,
      currency              as Currency,
      // Positionssumme
      @Semantics.amount.currencyCode: 'Currency'
      item_total            as ItemTotal,

      info                  as Info,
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
      _Order,
      _Customer
}
