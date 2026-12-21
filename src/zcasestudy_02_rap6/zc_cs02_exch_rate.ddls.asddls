@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZCS02_EXCH_RATE'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS02_EXCH_RATE
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_CS02_EXCH_RATE
  association [1..1] to ZR_CS02_EXCH_RATE as _BaseEntity on $projection.KURST = _BaseEntity.KURST and $projection.FCURR = _BaseEntity.FCURR and $projection.TCURR = _BaseEntity.TCURR and $projection.GDATU = _BaseEntity.GDATU
{
  key Kurst,
  @Consumption: {
    Valuehelpdefinition: [ {
      Entity.Element: 'Currency', 
      Entity.Name: 'I_CurrencyStdVH', 
      Useforvalidation: true
    } ]
  }
  key Fcurr,
  @Consumption: {
    Valuehelpdefinition: [ {
      Entity.Element: 'Currency', 
      Entity.Name: 'I_CurrencyStdVH', 
      Useforvalidation: true
    } ]
  }
  key Tcurr,
  @Consumption: {
    Valuehelpdefinition: [ {
      Entity.Element: 'Currency', 
      Entity.Name: 'I_CurrencyStdVH', 
      Useforvalidation: true
    } ]
  }
  key Gdatu,
  Ukurs,
  Ffact,
  Tfact,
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
