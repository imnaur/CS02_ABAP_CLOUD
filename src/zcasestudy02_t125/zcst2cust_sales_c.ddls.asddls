@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sales per customer'
define view entity ZCST2CUST_SALES_C
  as select from zcs02_custorders as Orders
    inner join   ZCS02CUSTOMERS_R as Customer
      on Customer.CustomerId = Orders.customer_id
{
  key Orders.customer_id          as CustomerId,
  key Orders.currency             as Currency,
      Customer.CompanyName        as CompanyName,
      Customer.LastName           as LastName,
      Customer.FirstName          as FirstName,
      @Semantics.amount.currencyCode: 'Currency'
      cast( sum( division( cast( Orders.order_total as abap.dec(15,2) )
                           * ( 100 - Orders.discount ), 100, 2 ) )
            as zcst2_order_total )   as SalesVolume,
      count( * )                  as OrderCount
}
where Orders.status <> 'ST'
group by Orders.customer_id,
         Orders.currency,
         Customer.CompanyName,
         Customer.LastName,
         Customer.FirstName
