@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection to order items'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_CS02_ORDERITEMS
  as projection on ZCS02ORDERITEMS_R
{
  key OrderId,
  key OrderItem,
      CustomerId,
      ItemId,
      @EndUserText.label: 'Description'
      ItemDescription,
      @EndUserText.label: 'Quantity'
      @Semantics.quantity.unitOfMeasure: 'Unit'
      Quantity,
      Unit,
      @Semantics.amount.currencyCode: 'Currency'
      Price,
      Currency,
      @Semantics.amount.currencyCode: 'Currency'
      ItemTotal,
      Info,
      // Admin fields
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt,
      /* Associations */
      _Customer : redirected to ZC_CS02_CUSTOMER,
      _Order    : redirected to parent ZC_CS02_CUSTORDERS
}
