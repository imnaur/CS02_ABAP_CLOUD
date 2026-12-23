@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection to Customer orders'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_CS02_CUSTORDERS
  as projection on ZCS02CUST_ORDERS_R
{
  key OrderId,
  key CustomerId,
      OrderDate,
      @Semantics.amount.currencyCode: 'Currency'
      OrderTotal,
      Currency,
      Discount,
      Info,
      @ObjectModel.text.element: [ 'StatusText' ]
      Status,
      @EndUserText.label: 'Status Text'
      StatusText,
      // Admin Fields
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt,
      StatusCriticality,
      /* Associations */
      _Customer : redirected to parent ZC_CS02_CUSTOMER,
      _Items    : redirected to composition child ZC_CS02_ORDERITEMS
}
