@EndUserText.label: 'Customer Contact Interface View'
@AccessControl.authorizationCheck: #CHECK
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_CS02_CONTACT
  as select from zcs02_contact

  // Zuordnung zum Kunden
  association to parent ZI_CS02_CUSTOMER as _Customer on $projection.CustomerId = _Customer.CustomerId

{
  key contact_id            as ContactId,

      customer_id           as CustomerId,

      // Kontaktdaten
      contact_type          as ContactType,

      case contact_type
      when 'T' then cast( 'Telephone' as abap.char(10) )
      when 'E' then cast( 'Email' as abap.char(10) )
      when 'F' then cast( 'Fax' as abap.char(10) )
      else cast( contact_type as abap.char(10) )
      end                   as ContactTypeText,
      contact_value         as ContactValue,
      is_favorite           as IsFavorite,
      // Herkunft
      source                as Source,


      case source
       when 'I' then cast( 'Import' as abap.char(10) )
        when 'M' then cast( 'Manual' as abap.char(10) )
        else cast( source as abap.char(10) )
      end                   as SourceText,

      // Verwaltungsfelder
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

      // Parent-Assoziation
      _Customer
}
