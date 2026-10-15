# Naming

Read before creating any repository object or naming data objects.

## Repository objects

### RW-NAM-001 — Customer-environment naming comes first (Mandatory)

Before creating a class, interface, table, structure, table type, data element, domain, CDS, program, function group, message class, transaction or enhancement:

1. List objects of the same type in the target package:
   ```sql
   SELECT obj_name FROM tadir WHERE pgmid = 'R3TR' AND object = 'CLAS' AND devclass = '<PACKAGE>'
   ```
2. If the package has none, look at other customer packages (`Z*`), preferably of the same module/area.
3. Only if nothing exists, use SAP's recommended naming.

Copy the pattern you find, including the position of the module and object-type abbreviation.
Example: an SD class must be `ZSDCL_*`, `ZCLSD_*` or `ZCL_SD_*` — whichever the system already uses.

Typical project pattern observed in Redware projects (use only if the environment matches it):
`Z<project/module>` + type abbreviation + name or number, e.g. `ZCOMCL_ADD_ENTRY` (class), `ZCOMT0001` (table), `ZCOMS0001` (structure), `ZCOMDE_STATUS` (data element), `ZCOMDO_STATUS` (domain), `ZCOMPR_0001` (program).

### RW-NAM-002 — Product prefixes only inside product packages (Forbidden elsewhere)

Redware and Next4S sell SAP products as SaaS. Their prefixes are reserved for objects inside the product's own package. Never use them for customer project objects.

| Product | Prefixes | Packages |
|---|---|---|
| Next4S CheckSpot | `ZNXTCKS*`, `ZNEXT4S*` | `ZNEXT4S_CHECKSPOT`, `ZNEXT4S_CHECKSPOT_BDSET` |
| Redware Material Solution | `ZRDWMS*`, `ZRDW*` | `ZRDW_MATERIAL_SOLUTION` |
| Simple WMS (legacy, now Next4S) | `ZSWMS*`, `ZSLAB*` | `ZSIMPLE_RECEIPT`, `ZSIMPLE_LAB`, other `ZSIMPLE_*` |
| New Next4S objects | `ZNEXT4S*`, `ZNXT*` | Next4S product packages |

Also never reuse a product's utility class (e.g. its `get_bapiret2`) in a customer project; create the project's own.

### RW-NAM-005 — Table type number mirrors its line type (Mandatory)

A DDIC table type reuses the number of its base structure or table; the suffix/infix follows the environment.

- `ZSDT0025` → `ZSDTT0025`
- `ZSDS0001` → `ZSDTT0001` or `ZSDS0001_TAB`

Without an environment pattern prefer the `TT` form.

### RW-NAM-006 — CDS names (Recommended)

Without an environment pattern use SAP VDM prefixes: `ZI_` interface/basic view, `ZC_` consumption/projection, `ZR_` RAP root — entity name in UpperCamelCase like SAP (`ZI_SalesOrderItem`, `ZC_CommissionHeader`). Details in [cds.md](cds.md).

### RW-ODT-001 — SEGW-generated classes (Mandatory)

SEGW proposes `ZCL_Z<project>_MPC`, `_MPC_EXT`, `_DPC`, `_DPC_EXT`. Rename all four in the generation dialog to the environment pattern:
`ZCL_ZFI_CASH_FLOW_DPC_EXT` → `ZFICL_CASH_FLOW_DPC_EXT` (or `ZCLFI_…`, per environment).

If the classes were already generated with default names, tell the user to delete them and regenerate with the correct names before any further development.

### RW-ENH-001 — Enhancements and BAdI implementations (Recommended)

Follow the environment pattern. Without one, put the module first and then the BAdI name: `Z<module>_<BADI_NAME>`. The implementing class follows the environment's class pattern.

## Data objects

### RW-NAM-003 — No Hungarian notation (Mandatory)

Applies to local and global variables, attributes, method parameters, field symbols, references, structures and internal tables.

```abap
" correct
DATA customer  TYPE kunnr.
DATA customers TYPE TABLE OF kna1.
DATA service   TYPE REF TO zsdcl_customer_service.
FIELD-SYMBOLS <customer> TYPE kna1.
METHODS constructor IMPORTING material TYPE matnr.

" wrong
DATA lv_customer  TYPE kunnr.
DATA lt_customers TYPE TABLE OF kna1.
DATA lo_service   TYPE REF TO zsdcl_customer_service.
METHODS constructor IMPORTING iv_material TYPE matnr.
```

Legacy: inside an existing object or method that already uses prefixes, keep its style to avoid mixing; new methods/objects follow this rule.

### RW-NAM-004 — Allowed prefixes (Recommended)

Constants may use `c_`; local types may use `ty_` (structure/elementary) and `tt_` (table type).
Constants are only for stable technical values; organisational values (document types, company codes, accounts…) never become constants — see RW-CFG-001 in [classes.md](classes.md).

```abap
CONSTANTS c_posting_key_debit TYPE bschl VALUE '40'.
TYPES: BEGIN OF ty_document_key,
         accounting_document TYPE belnr_d,
         fiscal_year         TYPE gjahr,
       END OF ty_document_key.
TYPES tt_document_keys TYPE STANDARD TABLE OF ty_document_key WITH DEFAULT KEY.
```

### RW-NAM-008 — Business names, plural tables, singular structures (Mandatory)

Name after the business concept, in English, even if longer. Tables plural, structures singular. No technical suffixes (`_line`, `_table`, `_tab`, `_struc`) and no bare table names.

```abap
" correct
DATA materials             TYPE TABLE OF mara.
DATA material_descriptions TYPE TABLE OF makt.
DATA material              TYPE mara.

" wrong
DATA mara_table TYPE TABLE OF mara.
DATA makt_table TYPE TABLE OF makt.
DATA mara_line  TYPE mara.
```

(`_TAB` as a DDIC table-type suffix under RW-NAM-005 is a repository object name, not a data object name.)

### RW-NAM-007 — Returning parameter `return` (Mandatory)

Every functional method uses `RETURNING VALUE(return)`, including predicates (`is_*`, `has_*`). This deliberately differs from Clean ABAP's `result`.
Applies to methods you declare. Signatures defined by SAP frameworks (DPC redefinitions, RAP handler `RESULT`, BAdI interfaces, event handlers) keep their given parameter names.

```abap
METHODS has_errors RETURNING VALUE(return) TYPE abap_bool.
```

### RW-GEN-002 — English (Mandatory)

All identifiers are in English. User-facing texts are Portuguese (see [abap-style.md](abap-style.md), RW-TXT-001).
