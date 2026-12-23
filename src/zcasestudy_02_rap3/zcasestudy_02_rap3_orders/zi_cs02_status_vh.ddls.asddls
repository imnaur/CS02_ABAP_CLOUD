@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Order status value help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZI_CS02_STATUS_VH
  as select from zcs02_status

  association [0..*] to ZI_CS02_STATUS_TEXT as _Text on $projection.Status = _Text.Status

{
      @ObjectModel.text.association: '_Text'
  key status as Status,
      _Text
}
