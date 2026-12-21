@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View for  status text and translation'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZCS02_STATUSTEXT_R
  as select from zcs02_statustext

{
      @Semantics.language: true
  key language as Language,
      @Semantics.text: true
  key status   as Status,
      text     as Text
}
