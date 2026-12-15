CLASS zcl_cs02_status_fill DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_cs02_status_fill IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

*  INSERT zcs02_status from table @( value #(
*  ( status = 'BO' )
*  ( status = 'BA' )
*  ( status = 'BB' )
*  ( status = 'BN' )
*  ( status = 'ST' ) )
*  ).
*
    MODIFY zcs02_statustext FROM TABLE @( VALUE #(
    ( language = 'D' status = 'BO' text = 'Bestellung nicht bezahlt' )
    ( language = 'D' status = 'BA' text = 'Bestellung ausgeliefert' )
    ( language = 'D' status = 'BB' text = 'Bestellung bezahlt' )
    ( language = 'D' status = 'BN' text = 'Bestellung neu' )
    ( language = 'D' status = 'ST' text = 'Bestellung storniert' )
     ) ).
    out->write( 'Table filled with values!' ).


*    MODIFY zcs02_statustext FROM TABLE @( VALUE #(
*    ( language = 'F' status = 'BO' text = 'Commande non payée' )
*    ( language = 'F' status = 'BA' text = 'Commande livrée' )
*    ( language = 'F' status = 'BB' text = 'Commande payée' )
*    ( language = 'F' status = 'BN' text = 'Nouvelle commande' )
*    ( language = 'F' status = 'ST' text = 'Commande annulée' )
*     ) ).
*    out->write( 'Table filled with values!' ).


*    MODIFY zcs02_statustext FROM TABLE @( VALUE #(
*    ( language = 'I' status = 'BO' text = 'Ordine non pagato' )
*    ( language = 'I' status = 'BA' text = 'Ordine consegnato' )
*    ( language = 'I' status = 'BB' text = 'Ordine pagato' )
*    ( language = 'I' status = 'BN' text = 'Nuovo ordine' )
*    ( language = 'I' status = 'ST' text = 'Ordine annullato' )
*     ) ).
*    out->write( 'Table filled with values!' ).


*        MODIFY zcs02_statustext FROM TABLE @( VALUE #(
*    ( language = 'J' status = 'BO' text = '未決済の注文' )
*    ( language = 'J' status = 'BA' text = '出荷済みの注文' )
*    ( language = 'J' status = 'BB' text = '決済済みの注文' )
*    ( language = 'J' status = 'BN' text = '新規注文' )
*    ( language = 'J' status = 'ST' text = 'キャンセルされた注文' )
*     ) ).
*    out->write( 'Table filled with values!' ).


  ENDMETHOD.
ENDCLASS.
