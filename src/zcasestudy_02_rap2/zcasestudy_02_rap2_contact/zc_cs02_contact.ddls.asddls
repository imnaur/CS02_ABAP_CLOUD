@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Customer Contact - Projection'
@Metadata.allowExtensions: true

define view entity ZC_CS02_CONTACT

  as projection on ZI_CS02_CONTACT
{
  key ContactId,
      CustomerId,

      @ObjectModel.text.element: ['ContactTypeText']

      @Consumption.valueHelpDefinition: [{
      entity: {
      name: 'ZI_CS02_CONTACTTYPE_VH',
      element: 'ContactType'
      }
      }]
      


      ContactType,
      ContactTypeText,

      ContactValue,
      IsFavorite,
      Source,
      SourceText,


      // Verwaltungsfelder
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt,

      // Parent-Assoziation

      _Customer : redirected to parent ZC_CS02_CUSTOMER
}
