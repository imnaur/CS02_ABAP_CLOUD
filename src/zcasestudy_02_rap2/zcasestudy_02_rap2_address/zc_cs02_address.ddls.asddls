@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Customer Address - Projection'
@Metadata.allowExtensions: true

define view entity ZC_CS02_ADDRESS

  as projection on ZI_CS02_ADDRESS
{
  key AddressId,
      CustomerId,
      Street,
      Postcode,
      City,
      Country,
      IsMain, 
      Source,
      SourceText,

      // Verwaltungsfelder
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt,

      // Assoziationen
      _Country,
      _Customer : redirected to parent ZC_CS02_CUSTOMER
}
