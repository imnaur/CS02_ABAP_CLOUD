@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Orders with Parameter'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZCST2CUST_ORDERS_R

with parameters

p_customerid : zcst2_customer_id


  as select from zcs02_custorders
  
 // Zugehöriger Kunde
 
 association [0..1] to ZCS02CUSTOMERS_R as _Customer
     on $projection.CustomerId = _Customer.CustomerId
     
     {
  key order_id              as OrderId,
  key customer_id           as CustomerId,
      order_date            as OrderDate,

      @Semantics.amount.currencyCode: 'Currency'
      order_total           as OrderTotal,

      currency              as Currency,
      discount              as Discount,
      info                  as Info,
      status                as Status,
      created_by            as CreatedBy,
      created_at            as CreatedAt,
      last_changed_by       as LastChangedBy,
      last_changed_at       as LastChangedAt,
      local_last_changed_at as LocalLastChangedAt,
      // Kundenassotiation
      _Customer
      
      
}

where customer_id = $parameters.p_customerid
