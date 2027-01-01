@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZCS02_IMPORTS'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS02_IMPORTS
  provider contract transactional_query
  as projection on ZR_CS02_IMPORTS
  association [1..1] to ZR_CS02_IMPORTS as _BaseEntity on $projection.ImportID = _BaseEntity.ImportID
{
  key ImportID,
      CustomerID,
      CompanyName,
      Street,
      Postcode,
      City,
      ContactType,
      ContactValue,
      IsProcessed,
      Criticality,
      ErrorText,
      @Semantics: {
        user.createdBy: true
      }
      CreatedBy,
      @Semantics: {
        systemDateTime.createdAt: true
      }
      CreatedAt,
      @Semantics: {
        user.lastChangedBy: true
      }
      LastChangedBy,
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      LastChangedAt,
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      LocalLastChangedAt,
      _BaseEntity
}
