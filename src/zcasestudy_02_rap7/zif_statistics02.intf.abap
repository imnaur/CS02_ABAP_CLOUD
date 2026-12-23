INTERFACE zif_statistics02 PUBLIC.

  TYPES ty_amount TYPE p LENGTH 15 DECIMALS 2.

  "! Durchschnittlicher Umsatz pro Bestellung eines Kunden im Geschäftsjahr
  METHODS average_sales
    IMPORTING im_v_customer_id   TYPE zcst2_customer_id
              im_v_key_date      TYPE d OPTIONAL
    RETURNING VALUE(re_v_amount) TYPE ty_amount.

  "! Größte Einzelbestellung eines Kunden (über alle Jahre)
  METHODS max_sales
    IMPORTING im_v_customer_id   TYPE zcst2_customer_id
    RETURNING VALUE(re_v_amount) TYPE ty_amount.

  "! Durchschnittlicher Umsatz pro Tag im Geschäftsjahr (alle Kunden)
  METHODS day_sales
    IMPORTING im_v_key_date      TYPE d OPTIONAL
    RETURNING VALUE(re_v_amount) TYPE ty_amount.

ENDINTERFACE.
