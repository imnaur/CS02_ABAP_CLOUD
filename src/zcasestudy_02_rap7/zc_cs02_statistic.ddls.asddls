@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZCS02_STATISTIC'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CS02_STATISTIC
  provider contract transactional_query
  as projection on ZR_CS02_STATISTIC
  association [1..1] to ZR_CS02_STATISTIC as _BaseEntity on $projection.StatID = _BaseEntity.StatID
{
  key StatID,
  @EndUserText.label: 'Interface'
  InterfaceName,
  @EndUserText.label: 'Implementing Class'
  ClassName,
  IsActive,
  Description,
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
