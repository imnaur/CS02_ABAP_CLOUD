@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZCS02_IMPORTS'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS02_IMPORTS
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_CS02_IMPORTS
  association [1..1] to ZR_CS02_IMPORTS as _BaseEntity on $projection.IMPORTID = _BaseEntity.IMPORTID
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
  ErrorText,
  @Semantics: {
    User.Createdby: true
  }
  CreatedBy,
  @Semantics: {
    Systemdatetime.Createdat: true
  }
  CreatedAt,
  @Semantics: {
    User.Lastchangedby: true
  }
  LastChangedBy,
  @Semantics: {
    Systemdatetime.Lastchangedat: true
  }
  LastChangedAt,
  @Semantics: {
    Systemdatetime.Localinstancelastchangedat: true
  }
  LocalLastChangedAt,
  _BaseEntity
}
