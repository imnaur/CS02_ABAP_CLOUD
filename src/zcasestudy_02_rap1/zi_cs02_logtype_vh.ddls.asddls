@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help Log Type'
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZI_CS02_LOGTYPE_VH as select distinct from zcs02_log
{
    @ObjectModel.text.element: ['LogTypeText']
  key log_type as LogType,

      case log_type
        when 'E' then 'Error'
        when 'W' then 'Warning'
        when 'I' then 'Info'
        else 'Unbekannt'
      end      as LogTypeText
}
