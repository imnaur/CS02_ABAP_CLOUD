@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Order status text'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_CS02_STATUS_TEXT
  as select from zcs02_statustext
{
      @Semantics.language: true
  key language as Language,
  key status   as Status,
      @Semantics.text: true
      text     as StatusText
}
