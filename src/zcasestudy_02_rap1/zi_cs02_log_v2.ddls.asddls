@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Import Log'
@UI.presentationVariant: [{
  sortOrder:      [{ by: 'LogTimeStamp', direction: #DESC }],
  visualizations: [{ type: #AS_LINEITEM }]
}]
define root view entity ZI_CS02_LOG_V2
  as select from zcs02_log
{

       @UI.lineItem: [{ position: 10, label: 'Log-ID'}]
   key log_id        as LogId,
   
       @UI.lineItem: [{ position: 20, label: 'Typ',
                        criticality: 'LogTypeCriticality',
                        criticalityRepresentation: #WITH_ICON }]
       @UI.selectionField: [{ position: 10 }]
       @ObjectModel.text.element: ['LogTypeText']
       @UI.textArrangement: #TEXT_ONLY
       @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_CS02_LOGTYPE_VH', element: 'LogType' } }]
       log_type      as LogType,
       
       @UI.hidden: true
       case log_type
         when 'E' then 'Error'
         when 'W' then 'Warning'
         when 'I' then 'Info'
         else 'Unbekannt'
       end          as LogTypeText,

       @UI.hidden: true
        case log_type
          when 'E' then 1
          when 'W' then 2
          when 'I' then 3
          else 0
        end         as LogTypeCriticality,
       
       @UI.lineItem: [{ position: 30, label: 'Zeitpunkt' }]
       @UI.selectionField: [{ position: 20 }]
       log_timestamp as LogTimeStamp,
       
       @UI.lineItem: [{ position: 40, label: 'Meldung',
                       cssDefault.width: '80rem',
                       importance: #HIGH }]
       log_comment   as LogComment

}
