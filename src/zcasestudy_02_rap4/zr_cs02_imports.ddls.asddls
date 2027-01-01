@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZCS02_IMPORTS'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_CS02_IMPORTS
  as select from zcs02_imports
{
  key import_id             as ImportID,
      customer_id           as CustomerID,
      company_name          as CompanyName,
      street                as Street,
      postcode              as Postcode,
      city                  as City,
      contact_type          as ContactType,
      contact_value         as ContactValue,
      is_processed          as IsProcessed,
      error_text            as ErrorText,
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.lastChangedBy: true
      last_changed_by       as LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @UI.hidden: true
      case is_processed
      when 'X' then 3
      else 2
      end                   as Criticality
}
