@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.resultSet.sizeCategory: #XS
@EndUserText.label: 'Articles Value Help'
@Metadata.ignorePropagatedAnnotations: true
@Search.searchable: true
define view entity ZI_CS02_ARTICLES_VH
  as select from zcs02_article
{
@ObjectModel.text.element: ['ItemDescription']
      @Search.defaultSearchElement: true
  key item_id          as ItemId,
  @Search.defaultSearchElement: true
      item_description as ItemDescription,
      @Semantics.amount.currencyCode: 'Currency'
      price            as Price,
      currency         as Currency,
      @Semantics.quantity.unitOfMeasure: 'Unit'
      default_quantity as DefaultQuantity,
      unit             as Unit
}
