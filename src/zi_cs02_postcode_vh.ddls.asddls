@EndUserText.label: 'Value Help for Postal Codes and Cities'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true

@ObjectModel.usageType: {
  serviceQuality: #A,
  sizeCategory: #S,
  dataClass: #MASTER
}

@Search.searchable: true

define view entity ZI_CS02_POSTCODE_VH
  as select from zcs02_postcode
{
  key country as Country,

      @Search.defaultSearchElement: true
  key postcode as Postcode,

      @Search.defaultSearchElement: true
  key city as City
}
