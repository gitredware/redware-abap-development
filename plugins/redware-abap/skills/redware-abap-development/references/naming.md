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
| Next4S platform (new objects) | `ZNX4S*` namespace for every object type (RW-NAM-010); CDS layers in RW-NAM-009 | `ZNEXT4S_ERP_ADDON` (S/4HANA), `ZNEXT4S_DICTIONARY`, `ZNEXT4S_CODE`, `ZNEXT4S_VIEW`, `ZNEXT4S_API` (EWM) |

Also never reuse a product's utility class (e.g. its `get_bapiret2`) in a customer project; create the project's own.

### RW-NAM-005 — Table type number mirrors its line type (Mandatory)

A DDIC table type reuses the number of its base structure or table; the suffix/infix follows the environment.

- `ZSDT0025` → `ZSDTT0025`
- `ZSDS0001` → `ZSDTT0001` or `ZSDS0001_TAB`

Without an environment pattern prefer the `TT` form.
Exception: Next4S platform packages always use the `_TAB` suffix (`ZNX4SS0001_TAB`, RW-NAM-010).

### RW-NAM-006 — CDS names (Recommended)

Without an environment pattern use SAP VDM prefixes: `ZI_` interface/basic view, `ZC_` consumption/projection, `ZR_` RAP root — entity name in UpperCamelCase like SAP (`ZI_SalesOrderItem`, `ZC_CommissionHeader`). Details in [cds.md](cds.md).
Exception: new CDS objects in `ZNEXT4S*` packages follow RW-NAM-009.

### RW-NAM-009 — Next4S CDS layers in `ZNEXT4S*` packages (Mandatory)

Every **new** CDS object (data definition and access control) created in a package starting with `ZNEXT4S` is named:

`ZNX4S` + layer letter(s) + `_` + ENTITY_NAME in UPPER_SNAKE_CASE (English business name, uppercase, one underscore between words). Never UpperCamelCase in these packages. Element names inside the view keep UpperCamelCase (RW-CDS-002).

| Layer | Prefix | Purpose | May consume | Consumed by |
|---|---|---|---|---|
| Basic | `ZNX4SB_` | The most basic view over one source: no joins, relations only as `association`; `where` only for fixed technical filters (e.g. deleted/inactive records), never business filters. Never accessed directly by ABAP or apps. | one table / SAP standard view | `ZNX4SI_`, `ZNX4SC_`, `ZNX4SP_`, `ZNX4SVH_` |
| System | `ZNX4SS_` | System data for the apps: user settings, system settings, app state, hostnames, theme and similar. | tables, `ZNX4SB_` | any layer |
| Intermediate | `ZNX4SI_` | Preparation for consumption: joins, aggregations, calculations. | `ZNX4SB_`, `ZNX4SS_`, other `ZNX4SI_` | `ZNX4SI_`, `ZNX4SC_`, `ZNX4SP_` |
| Consumption | `ZNX4SC_` | Final business view, the highest level of the stack (material, batch, conference order, customizing), **shared and reused** in many places. Consumed by the UI5 apps and by ABAP (`SELECT`s, the object's class, its API). Carries associations and authorization (`@AccessControl.authorizationCheck: #CHECK`; `#NOT_REQUIRED` for `_CFG` views). **Never consumed by another CDS.** | `ZNX4SB_`, `ZNX4SI_`, `ZNX4SS_`; a customizing table directly for `_CFG` views | ABAP, OData/UI5 only |
| Application-specific consumption | `ZNX4SP_` | Almost a `ZNX4SC_`, but built for **one specific application**: a report, an ALV, one app screen (e.g. the batch adjustment report). May hold business data, shaped for that one use. If a second consumer needs it, it becomes a `ZNX4SC_`. **Never consumed by another CDS.** | `ZNX4SB_`, `ZNX4SI_`, `ZNX4SS_` | its one report / ALV / app only |
| Value help | `ZNX4SVH_` | Value helps (`@ObjectModel.dataCategory: #VALUE_HELP`, `@Consumption.valueHelpDefinition` targets). | `ZNX4SB_`, `ZNX4SI_`, `ZNX4SS_` | annotations of other views, apps |
| Access control | `ZNX4SA_` | DCL, mandatory for `ZNX4SC_` (except `_CFG` customizing views), optional for `ZNX4SP_` (when its data needs an authorization check). Same entity name as the protected view. Other layers do not get a DCL. | — | — |

Examples:

- `ZNX4SB_STORAGE_LOCATIONS`, `ZNX4SI_CONFERENCE_ITEMS`, `ZNX4SC_CONFERENCE_ORDER`, `ZNX4SVH_PLANTS`, `ZNX4SS_USER_SETTINGS`, `ZNX4SS_APP_STATE`, `ZNX4SP_CONF_BATCH_ADJUSTMENT`.
- Platform objects documented in Confluence: `ZNX4SC_MATERIAL_PLANT`, `ZNX4SC_BATCH`, `ZNX4SC_CONFERENCE_HDR`, `ZNX4SC_CONF_INCIDENT_HDR`.
- Views over customizing tables end in `_CFG`: `ZNX4SC_PLANT_CFG`, `ZNX4SC_CONF_SCENARIO_CFG`.
- `_CFG` views do not need a `ZNX4SB_` underneath: `ZNX4SC_PLANT_CFG` may `select from znx4st0001` directly. Create `ZNX4SB_<NAME>_CFG` only when another CDS must read or associate the table (e.g. `ZNX4SB_CONF_SCENARIO_CFG`, associated from the conference order basic) or when the same technical filter would repeat in several views.
- `_CFG` views carry no authorization: `@AccessControl.authorizationCheck: #NOT_REQUIRED` and no `ZNX4SA_` DCL. Customizing is not restricted by organizational data; access to maintain it is controlled elsewhere (maintenance views, transactions).
- Access control of `ZNX4SC_CONFERENCE_ORDER` → `ZNX4SA_CONFERENCE_ORDER`.
- Wrong: `ZNX4SC_ConferenceOrder`, `ZNX4SA_ConferenceOrder`.

Rules:

- This is the Next4S product standard and deliberately differs from SAP VDM (`I_`/`C_`) and from RW-NAM-001: do not copy the legacy names found in these packages (`ZNEXT4SCDS_*`, `ZNXTCKSCDS_*`, `ZRDWMSDDL_*`). Existing objects keep their names when maintained; do not rename them unless asked.
- Need a join or a business filter on a basic? Create a `ZNX4SI_` view on top of it instead.
- Need data from a `ZNX4SC_` / `ZNX4SP_` in another view? Move the logic to a `ZNX4SI_` and let both consume it.
- Which layer for app-related data? Business data used in more than one place → `ZNX4SC_`. Data shaped for one report, ALV or app screen → `ZNX4SP_`. User/system settings and app state → `ZNX4SS_`.
- DDLS names are limited to 30 characters, so keep the entity name short (`ZNX4SVH_` already uses 8); abbreviate words if needed, keeping the underscores. Use the abbreviations already in use (`CONF`, `HDR`, `ITM`, `REC`, `STGE_LOC`, `CFG`, see RW-NAM-010).
- In the platform, CDS objects live in `ZNEXT4S_VIEW` (EWM) or `ZNEXT4S_ERP_ADDON` (S/4HANA) (RW-NAM-010).
- Only inside `ZNEXT4S*` packages; never in customer projects (RW-NAM-002).

### RW-NAM-010 — Next4S platform namespace `ZNX4S` (Mandatory)

Source: Next4S Confluence, space NX4S — pages *ABAP Namespace*, *Naming Conventions* and the business-object pages (*Configurações*, *Ordem de Conferência*, *Material*, *Lote*, *Unidade Comercial*). When the Confluence is reachable (Atlassian MCP), check it for the latest list of objects before creating one.

Every **new** repository object of the Next4S platform is named `ZNX4S` + object abbreviation + description or sequential number. Descriptions are English technical names in UPPER_SNAKE_CASE from the glossary below.

#### Packages

| System | Package | Contents |
|---|---|---|
| S/4HANA | `ZNEXT4S_ERP_ADDON` | RFC function modules, classes and CDS the platform needs on the ERP side |
| EWM | `ZNEXT4S_DICTIONARY` | Database tables, search helps, domains, data elements, structures, table types, transactions, maintenance views (with their function group), authorization objects |
| EWM | `ZNEXT4S_CODE` | Programs, classes, interfaces, includes, function groups, enhancement spots |
| EWM | `ZNEXT4S_VIEW` | CDS (RW-NAM-009) |
| EWM | `ZNEXT4S_API` | Gateway (SEGW) services and their MPC/DPC classes |

Put each object in the package of its type.

#### Object names

| Object | Pattern | Example |
|---|---|---|
| Data element | `ZNX4SDE_<DESCRIPTION>` | `ZNX4SDE_CONFERENCE_SCENARIO` |
| Domain | `ZNX4SDO_<DESCRIPTION>` — same description as its data element | `ZNX4SDO_CONFERENCE_SCENARIO` |
| Structure | `ZNX4SS<nnnn>` | `ZNX4SS0001` |
| Table type | line type + `_TAB` | `ZNX4SS0001_TAB`, `ZNX4S_CONF_HDR_TAB` |
| Customizing table | `ZNX4ST<nnnn>` | `ZNX4ST0003` (cenários de conferência) |
| Transactional (application) table | `ZNX4S_<DESCRIPTION>` | `ZNX4S_CONF_HDR`, `ZNX4S_CONF_ITM` |
| Search help | `ZNX4SSH<nnnn>` | `ZNX4SSH0001` |
| Authorization object | `ZNX4SOB<nnn>` | `ZNX4SOB003` (ordem de conferência) |
| CDS | `ZNX4S<layer>_<DESCRIPTION>` (RW-NAM-009) | `ZNX4SC_MATERIAL_PLANT` |
| Class | `ZNX4SCL_<DESCRIPTION>` | `ZNX4SCL_CONFERENCE_ORDER`, `ZNX4SCL_MATERIAL` |
| Gateway service | `ZNX4S_<DESCRIPTION>_SRV` | `ZNX4S_MATERIAL_SRV`, `ZNX4S_CUSTOMIZING_SRV` |
| Customizing transaction | `ZNX4SCONFIG<nnnn>` | `ZNX4SCONFIG0001` |
| RF transaction | `ZNX4SRF<conference scenario>` | `ZNX4SRF` + scenario code |
| Transaction | `ZNX4STR<nnnn>` | `ZNX4STR0001` |
| Program | `ZNX4SPR<nnnn>` | `ZNX4SPR0001` |
| Migration program | `ZNX4SMIG<nnnn>` | `ZNX4SMIG0001` |
| Message class | `ZNX4SMC<nnnn>` | `ZNX4SMC0001` |
| View cluster (customizing) | `ZNX4SCLT<nnnn>` | `ZNX4SCLT0001` |
| Smart Form | `ZNX4SSF<nnnn>` | `ZNX4SSF0001` |

Rules:

- **Sequential numbers**: four digits (`0001`), except authorization objects (three digits, the name is limited to 10 characters). Take the next free number from the system (`SELECT obj_name FROM tadir WHERE obj_name LIKE 'ZNX4ST%'`) and from the Confluence object pages; never reuse a number. Without system access, mark the number as assumed.
- **Customizing or transactional?** Customizing tables (delivery class `C`, maintained in SM30/view cluster: centers, storage locations, scenarios, screen control, rules) take `T` + sequential. Application data (orders, items, records, incidents, logs) takes a description.
- **Transactional table names** are limited to 16 characters, so after `ZNX4S_` there are 10 left: short object abbreviation + `_` + three-letter part: `ZNX4S_CONF_HDR` (header), `_ITM` (item), `_REC` (records), `_INH` / `_INO` / `_INE` / `_INA` (incident header / objects / events / attachments). Reuse the object abbreviation already used by the business object.
- **One class and one service per business object**: `ZNX4SCL_MATERIAL` + `ZNX4S_MATERIAL_SRV` + `ZNX4SC_MATERIAL_*`. Sub-objects get their own class (`ZNX4SCL_CONFERENCE_RECORD`, `ZNX4SCL_CONFERENCE_INCIDENT`).
- **Not defined in Confluence** (interfaces, function groups, includes, enhancement spots, exception classes, MPC/DPC class names): follow the existing objects of the target package (RW-NAM-001); if there are none, ask and mark the name as assumed. Never fall back to `ZNEXT4S*` / `ZNXT*` object names.
- Overrides RW-NAM-001 and RW-NAM-005 (`TT` form) inside these packages. Existing objects keep their names when maintained.
- Legacy CheckSpot packages (`ZNEXT4S_CHECKSPOT*`) keep `ZNXTCKS*` for new non-CDS objects; their new CDS follow RW-NAM-009.
- Only inside Next4S product packages; never in customer projects (RW-NAM-002).

#### Glossary (Confluence *Naming Conventions*)

Use these technical names as `<DESCRIPTION>` in every object name, and their English forms in variables and CDS elements.

| Português | English | Technical |
|---|---|---|
| Cenário de conferência | Conference scenario | `CONFERENCE_SCENARIO` |
| Ordem de conferência | Conference order | `CONFERENCE_ORDER` |
| Registro de conferência | Conference record | `CONFERENCE_RECORD` |
| ID registro de conferência | Conference record ID | `CONFERENCE_RECORD_ID` |
| Incidente de conferência | Conference incident | `CONFERENCE_INCIDENT` |
| Score de conferência | Conference score | `CONFERENCE_SCORE` |
| Centro | Plant | `PLANT` |
| Depósito | Storage location | `STORAGE_LOCATION` |
| Unidade comercial | Handling unit | `HANDLING_UNIT` |

For a business term not in the glossary, ask the team and suggest adding it to the Confluence page.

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
