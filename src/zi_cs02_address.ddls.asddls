@EndUserText.label: 'Customer Address Interface View'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_CS02_ADDRESS
  as select from zcs02_address
  
    // Zuordnung zum Kunden
  association to parent ZI_CS02_CUSTOMER as _Customer
    on $projection.CustomerId = _Customer.CustomerId

  association [0..1] to I_Country as _Country
    on $projection.Country = _Country.Country

{
  key address_id as AddressId,

      customer_id as CustomerId,

      street as Street,

      // PLZ und Ort auswählen
      @Consumption.valueHelpDefinition: [{
        entity: {
          name: 'ZI_CS02_POSTCODE_VH',
          element: 'Postcode'
        },
        additionalBinding: [
          {
            localElement: 'Country',
            element: 'Country',
            usage: #FILTER
          },
          {
            localElement: 'City',
            element: 'City',
            usage: #RESULT
          }
        ]
      }]
      postcode as Postcode,

      city as City,

      // Land auswählen
      @ObjectModel.foreignKey.association: '_Country'
      @Consumption.valueHelpDefinition: [{
        entity: {
          name: 'I_Country',
          element: 'Country'
        }
      }]
      country as Country,

      is_main as IsMain,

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

      _Country,
      _Customer
}
