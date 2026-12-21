@EndUserText.label: 'Contact Type Value Help'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.resultSet.sizeCategory: #XS

define view entity ZI_CS02_CONTACTTYPE_VH
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(
    p_domain_name: 'ZCST2_D_CONTACT_TYPE' )
{
      // Kontakttyp und Beschreibung
      @ObjectModel.text.element: ['ContactTypeText']
  key cast( value_low as abap.char(1) ) as ContactType,

      @Semantics.text: true
      text as ContactTypeText
}
where language = $session.system_language
