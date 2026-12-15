@EndUserText.label: 'Customer Contact Interface View'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_CS02_CONTACT
  as select from zcs02_contact

  // Zuordnung zum Kunden
  association to parent ZI_CS02_CUSTOMER as _Customer
    on $projection.CustomerId = _Customer.CustomerId

{
  key contact_id as ContactId,

      customer_id as CustomerId,

      // Kontaktdaten
      contact_type as ContactType,
      contact_value as ContactValue,
      is_favorite as IsFavorite,

      // Verwaltungsfelder
      @Semantics.user.createdBy: true
      created_by as CreatedBy,

      @Semantics.systemDateTime.createdAt: true
      created_at as CreatedAt,

      @Semantics.user.lastChangedBy: true
      last_changed_by as LastChangedBy,

      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at as LastChangedAt,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,

      // Parent-Assoziation
      _Customer
}
