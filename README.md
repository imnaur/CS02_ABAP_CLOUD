# CS02_ABAP_CLOUD
Case study Team 02 - Abap Cloud

![ABAP](https://img.shields.io/badge/language-ABAP_Cloud-0FAAFF)
![Environment](https://img.shields.io/badge/ADT-Eclipse-2C2255)
![Status](https://img.shields.io/badge/status-%20in_process-brightgreen)


## Contents

Main package: `ZCASESTUDY02`

| Package | Description |
|---|---|
| `ZCASESTUDY_02_RAP1` | Fiori: log and protocol |
| `ZCASESTUDY_02_RAP2` | Customer management |
| `ZCASESTUDY_02_RAP3` | Fiori: orders and order items |
| `ZCASESTUDY_02_RAP4` | Fiori: import |
| `ZCASESTUDY_02_RAP5` | Fiori: settings |
| `ZCASESTUDY_02_RAP6` | Fiori: currency conversion |
| `ZCASESTUDY_02_RAP7` | Statistics |
| `ZCASESTUDY02_T125` | CDS views and extensions |
| `ZCASESTUDY02_06` | Sandbox |
| `ZCASESTUDY_02_05` | Private package |
| `ZCASESTUDY_02_07` | Private package |

---


### Dictionary
92 objects, including 41 data elements, 34 domains, 16 database tables and 1 structure.

**Data elements**

| Object | Topic |
|---|---|
| `ZCST2_CHANGE_RATE_DATE` | Exchange rate date |
| `ZCST2_CITY` | City |
| `ZCST2_CLASS_NAME_LIMITATION` | Maximum length for class and interface names |
| `ZCST2_COMPANY_NAME` | Company name |
| `ZCST2_CONTACT_TYPE` | Contact type |
| `ZCST2_CONTACT_VALUE` | Contact value |
| `ZCST2_CURRENCY` | Currency key |
| `ZCST2_CURRENCY_TARGET` | Target currency |
| `ZCST2_CUSTOMER_ID` | Customer identification |
| `ZCST2_DESCRIPTION` | Description for statistic |
| `ZCST2_DISCOUNT` | Discount |
| `ZCST2_EMAIL_REGEX` | Client-specific regular expression for email |
| `ZCST2_ERROR_TEXT` | Error text |
| `ZCST2_FACTOR` | Changing factor |
| `ZCST2_FIRST_NAME` | First name |
| `ZCST2_FY_START_MONTH` | Start of fiscal year (month) |
| `ZCST2_INFO` | Information |
| `ZCST2_ITEM_ID` | Item identification |
| `ZCST2_ITEM_TOTAL` | Item total |
| `ZCST2_KURST` | Type |
| `ZCST2_LANGUAGE` | Communication language |
| `ZCST2_LAST_NAME` | Last name |
| `ZCST2_LOG_TYPE` | Log type |
| `ZCST2_MEMO` | General information |
| `ZCST2_ORDER_DATE` | Order date |
| `ZCST2_ORDER_ID` | Order identification |
| `ZCST2_ORDER_ITEM` | Order item |
| `ZCST2_ORDER_TOTAL` | Order total |
| `ZCST2_POSTCODE` | Postcode |
| `ZCST2_PRICE` | Price |
| `ZCST2_SALES_VOLUME` | Total sales volume |
| `ZCST2_SALES_VOLUME_TARGET` | Sales volume in target currency |
| `ZCST2_SALUTATION` | Salutation |
| `ZCST2_SETTINGS_ID` | Settings ID |
| `ZCST2_SOURCE` | Source of data |
| `ZCST2_STATUS` | Status |
| `ZCST2_STREET` | Address |
| `ZCST2_UKURS` | Exchange rate |
| `ZCST2_URL` | Website address |
| `ZCST2_WEBLOGIN` | Web login |
| `ZCST2_WEBPW` | Web password |


### Database tables

| Table | Topic |
|---|---|
| `ZCS02_ADDRESS` | Customer addresses |
| `ZCS02_ARTICLE` | Articles |
| `ZCS02_CONTACT` | Customer contact data |
| `ZCS02_CUSTOMERS` | Customer master data |
| `ZCS02_CUSTORDERS` | Customer orders |
| `ZCS02_EXCH_RATE` | Exchange rates (modelled on TCURR) |
| `ZCS02_IMPORTS` | Failed import attempts |
| `ZCS02_LOG` | Logging information |
| `ZCS02_ORDERITEMS` | Order items |
| `ZCS02_POSTCODE` | Postal codes and cities |
| `ZCS02_SETTINGS` | Client settings |
| `ZCS02_STATISTIC` | Statistics configuration |
| `ZCS02_STATUS` | Order status |
| `ZCS02_STATUSTEXT` | Translatable status texts |
| `ZCS02_TEST_IMP1` | Import test data, initial |
| `ZCS02_TEST_IMP2` | Import test data, updated |

### Classes

| Class | Topic |
|---|---|
| `ZCL_CS02_CURRENCY_CONVERTER` | Currency converter |
| `ZCL_CS02_CUSTOMER_IMPORT` | Customer import logic |
| `ZCL_CS02_ECB_RATES` | Currency rate loader (ECB) |
| `ZCL_CS02_ECB_RATES_JOB` | Automatic ECB job |
| `ZCL_CS02_IMPORT_BADI_DEFAULT` | BAdI implementation for the import |
| `ZCL_CS02_LOGGER` | Logging to the database |
| `ZCL_CS02_NUMBER_GENERATOR` | Central number generator |
| `ZCL_CS02_NUMBER_RANGE_SETUP` | Number range interval setup |
| `ZCL_CS02_ORDER_NUMRANGE_SETUP` | Number range interval setup for orders |
| `ZCL_CS02_POSTCODE_FILL` | Fills the postal code table |
| `ZCL_CS02_RESET_IMPORT` | Clears customers, addresses and contacts |
| `ZCL_CS02_STATUS_FILL` | Fills the status values |
| `ZCL_CS02_TEST_IMPORT_FILL` | Fills the import test tables |
| `ZCL_CS02_VALIDATOR` | Validations |
| `ZCX_CS02_CURRENCY` | Currency converter exception |
| `ZCX_CS02_IMPORT` | Import exception |

### Interfaces

| Interface | Topic |
|---|---|
| `ZIF_CS02_CONSTANTS` | Project constants |
| `ZIF_CS02_IMPORT_BADI` | BAdI interface for the customer import |

### Message classes

| Object | Topic |
|---|---|
| `ZCS02_IMPORT` | Messages of the customer import |

### Another apps:

Clarification app for faulty import rows (IMP-09)

A RAP app with draft on ZCS02_IMPORTS (ZR_CS02_IMPORTS, ZC_CS02_IMPORTS).

Open cases can be displayed and corrected.
'Übernehmen' or 'Accept' validates the row again and creates customer, address and contact.
'Verwerfen' or 'Discard' closes the row and writes a log entry.
Nothing is deleted by this app; processed rows are marked with IS_PROCESSED (abap_true).

### CDS, access control and authorizations

| Object type | Content |

---

## Final task

| Object | Description |

---

## How to run

1. Install [ABAP Development Tools](https://tools.eu1.hana.ondemand.com/) for Eclipse and connect to an ABAP Cloud system.
2. Install the abapGit plugin for ADT and link the package `ZCASESTUDY02` to this repository.
3. Pull the repository and activate all objects.
4. Run a class with **F9**. Classes implement `if_oo_adt_classrun`, and the output appears in the Console.
