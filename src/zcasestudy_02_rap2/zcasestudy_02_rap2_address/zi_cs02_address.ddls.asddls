@EndUserText.label: 'Customer Address Interface View'
@AccessControl.authorizationCheck: #CHECK
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_CS02_ADDRESS
  as select from zcs02_address

  // Zuordnung zum Kunden
  association        to parent ZI_CS02_CUSTOMER as _Customer on $projection.CustomerId = _Customer.CustomerId

  association [0..1] to I_Country               as _Country  on $projection.Country = _Country.Country


{
  key address_id            as AddressId,

      customer_id           as CustomerId,

      street                as Street,

      // PLZ nach Land filtern und Ort übernehmen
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

      // Ort nach Land und PLZ filtern
      @Consumption.valueHelpDefinition: [{
        entity: {
          name: 'ZI_CS02_POSTCODE_VH',
          element: 'City'
        },
        additionalBinding: [
          {
            localElement: 'Country',
            element: 'Country',
            usage: #FILTER
          },
          {
            localElement: 'Postcode',
            element: 'Postcode',
            usage: #FILTER
          }
        ]
      }]
      city                  as City,

      // Land auswählen
      @ObjectModel.foreignKey.association: '_Country'
      @Consumption.valueHelpDefinition: [{
        entity: {
          name: 'I_Country',
          element: 'Country'
        }
      }]
      country               as Country,

      is_main               as IsMain,
      source                as Source,

      case source
       when 'I' then cast( 'Import' as abap.char(10) )
        when 'M' then cast( 'Manual' as abap.char(10) )
        else cast( source as abap.char(10) )
      end                   as SourceText,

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

      _Country,
      _Customer
}
