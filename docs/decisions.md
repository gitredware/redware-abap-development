# Redware ABAP — Decision Register

Source of truth for the rules the `redware-abap-development` skill will enforce.
Every rule here was either stated by the Redware team or confirmed by them after code analysis.
Patterns seen in code but not yet confirmed live in [analysis.md](analysis.md), not here.

**Classification**

| Level | Meaning |
|---|---|
| Mandatory | Must be followed whenever applicable. |
| Recommended | Preferred; alternatives allowed with a reason. |
| Contextual | Depends on SAP release, technology or scenario. |
| Forbidden | Not allowed in new code unless an exception is explicitly approved. |
| Under evaluation | No consensus yet; the agent must not enforce it. |

**Rule priority** (highest first)

1. **Customer development workbook** (see RW-GEN-003). When a customer has one, it overrides this skill.
2. **Redware Standards** in this file, including the customer-environment naming rule (RW-NAM-001).
3. **SAP recommendations** (Clean ABAP, VDM, released APIs/CDS).
4. **General development practices.**

Objective correctness (security, data integrity, functional behaviour, release compatibility) is never traded for style: a convention never justifies incorrect code.

**Target platform:** SAP S/4HANA on-premise / private edition. Reference systems: S/4HANA 2021 (SAP_BASIS 756) and S/4HANA 2023 (SAP_BASIS 758). ABAP Cloud / BTP ABAP Environment is out of scope for now.

---

## Naming

### RW-NAM-001 — Customer-environment naming comes first
- **Level:** Mandatory
- **Rule:** Before creating any repository object (class, interface, table, structure, table type, data element, domain, CDS, program, function group, message class…), discover the naming pattern of the customer system and follow it:
  1. Inspect objects of the same type in the target package (e.g. `SELECT obj_name FROM tadir WHERE devclass = '<package>' AND object = 'CLAS'`).
  2. If the package is empty, inspect other customer packages (`Z*`, same module/area when possible).
  3. Only if nothing exists, use the SAP recommended naming.
- **Example:** creating an SD class at a customer — check whether existing classes are `ZSDCL_*`, `ZCLSD_*` or `ZCL_SD_*` and use that form.
- **Rationale:** Redware works in many customer systems; consistency with the customer's landscape matters more than a Redware-wide naming scheme.
- **Origin:** Interview (Luiz), 2026-10-15. Corroborated by `Z_COMISSOES` (Summit): `ZCOMCL_*`, `ZCOMDDL_*`, `ZCOMDE_*`, `ZCOMDO_*`, `ZCOMS0001`, `ZCOMT0001`.
- **Status:** Confirmed.

### RW-NAM-002 — Product prefixes only inside product packages
- **Level:** Forbidden (outside the product package)
- **Rule:** Prefixes of Redware / Next4S SaaS products must never be used for customer project objects. They are valid only for objects inside the product's own development package.

  | Product | Prefix(es) | Package(s) |
  |---|---|---|
  | Next4S CheckSpot | `ZNXTCKS*`, `ZNEXT4S*` | `ZNEXT4S_CHECKSPOT`, `ZNEXT4S_CHECKSPOT_BDSET` |
  | Redware Material Solution | `ZRDWMS*`, `ZRDW*` | `ZRDW_MATERIAL_SOLUTION` |
  | Simple WMS (legacy products, now Next4S) | `ZSWMS*`, `ZSLAB*` | `ZSIMPLE_RECEIPT`, `ZSIMPLE_LAB` (and other `ZSIMPLE_*`) |

  New Next4S platform objects use the `ZNX4S*` namespace (RW-NAM-010) in the packages `ZNEXT4S_ERP_ADDON` (S/4HANA), `ZNEXT4S_DICTIONARY`, `ZNEXT4S_CODE`, `ZNEXT4S_VIEW`, `ZNEXT4S_API` (EWM).
- **Origin:** Interview (Luiz), 2026-10-15.
- **Status:** Confirmed.

### RW-NAM-003 — No Hungarian notation for data objects
- **Level:** Mandatory
- **Applies to:** local variables, global variables, class attributes, method parameters, field symbols, references, structures and internal tables.
- **Correct:**
  ```abap
  DATA customer  TYPE kunnr.
  DATA customers TYPE TABLE OF kna1.
  DATA service   TYPE REF TO zcl_customer_service.
  FIELD-SYMBOLS <line> TYPE any.
  METHODS constructor IMPORTING material TYPE matnr.
  ```
- **Incorrect:**
  ```abap
  DATA lv_customer  TYPE kunnr.
  DATA lt_customers TYPE TABLE OF kna1.
  DATA lo_service   TYPE REF TO zcl_customer_service.
  FIELD-SYMBOLS <ls_line> TYPE any.
  METHODS constructor IMPORTING iv_material TYPE matnr.
  ```
- **Exceptions:** RW-NAM-004. Legacy code: when changing an existing object/method that already uses prefixes, keep the object's style to avoid mixing; new methods and new objects follow this rule.
- **Origin:** Interview, 2026-10-15. Corroborated by every class analysed (7 classes, 2 systems, 3+ authors).
- **Status:** Confirmed.

### RW-NAM-004 — Prefixes allowed for constants and local types
- **Level:** Recommended (permitted exception to RW-NAM-003)
- **Rule:** Constants may use `c_`; local types may use `ty_` (structure/elementary) and `tt_` (table type).
  ```abap
  CONSTANTS c_posting_key_debit TYPE bschl VALUE '40'.
  TYPES: BEGIN OF ty_doc_key, ... END OF ty_doc_key.
  TYPES tt_doc_keys TYPE STANDARD TABLE OF ty_doc_key WITH DEFAULT KEY.
  ```
- **Origin:** Interview, 2026-10-15. Observed in `ZCOMCL_COMMISSIONS_HANDLER` (class-relevant local types).
- **Status:** Confirmed.

### RW-NAM-005 — Table type number mirrors its line type
- **Level:** Mandatory
- **Rule:** A DDIC table type reuses the number of its base structure/table. The suffix/infix form follows the environment (RW-NAM-001).
  - `ZSDT0025` → `ZSDTT0025`
  - `ZSDS0001` → `ZSDS0001_TAB` or `ZSDTT0001`, depending on what the environment already uses.
- **Note:** Without an environment pattern, prefer the `TT` form (team lead preference); `_TAB` is acceptable.
- **Origin:** Interview, 2026-10-15. Corroborated by `ZCOMS0001_TAB`…`ZCOMS0007_TAB`, `ZNXTCKSS0025_TAB`.
- **Status:** Confirmed.

### RW-NAM-008 — Business names, plural tables, singular structures
- **Level:** Mandatory
- **Rule:** Name data objects after the business concept, in English, even if the name gets longer. Internal tables in plural, structures/work areas in singular. Do not use technical suffixes such as `_line`, `_table`, `_tab`, `_struc`, nor the table name itself (`mara`, `makt_table`).
- **Correct:**
  ```abap
  DATA materials             TYPE TABLE OF mara.
  DATA material_descriptions TYPE TABLE OF makt.
  DATA material              TYPE mara.
  ```
- **Incorrect:**
  ```abap
  DATA mara_table TYPE TABLE OF mara.
  DATA makt_table TYPE TABLE OF makt.
  DATA mara_line  TYPE mara.
  ```
- **Origin:** Interview, 2026-10-15. `ZRDWMSCL_GET_MATERIAL_DATA` (`mara_line`, `makt_table`) is legacy.
- **Status:** Confirmed.

### RW-NAM-007 — Returning parameter is named `return`
- **Level:** Mandatory
- **Rule:** Every functional method declares `RETURNING VALUE(return) TYPE …`, predicate methods included (`is_*`, `has_*`). Deliberate deviation from Clean ABAP (`result`).
- **Origin:** Interview, 2026-10-15; reconfirmed after `ZMCPCL_CARD_EXPENSES` (`blank`, `error` names are deviations).
- **Status:** Confirmed.

### RW-NAM-006 — CDS view entity naming (fallback)
- **Level:** Recommended
- **Rule:** When the customer environment has no CDS naming pattern, use SAP VDM prefixes: `ZI_` (interface/basic), `ZC_` (consumption/projection), `ZR_` (RAP root/business object), with the entity name in UpperCamelCase as SAP does (`ZI_SalesOrderItem`, `ZC_CommissionHeader`).
- **Origin:** Interview, 2026-10-15. Existing `Z<proj>DDL_*` names (e.g. `ZCOMDDL_*`) are an environment pattern, not a Redware standard.
- **Exception:** `ZNEXT4S*` packages use RW-NAM-009.
- **Status:** Confirmed.

### RW-NAM-009 — Next4S CDS layers in `ZNEXT4S*` packages
- **Level:** Mandatory
- **Rule:** New CDS objects in packages starting with `ZNEXT4S` are named `ZNX4S<layer>_<ENTITY_NAME>` in UPPER_SNAKE_CASE (`ZNX4SC_CONFERENCE_ORDER`), never UpperCamelCase; element names inside the views keep UpperCamelCase (RW-CDS-002):
  - `B` basic — no joins, associations only; `where` only for fixed technical filters (deleted/inactive records), never business filters; not accessed directly by ABAP/apps;
  - `S` system — system data for the apps: user settings, system settings, app state, hostnames, theme;
  - `I` intermediate — joins, aggregations, preparation for consumption; consumes `B`, `S` and other `I`;
  - `C` consumption — final business view, highest level of the stack, shared and reused in many places; consumed by UI5 apps and ABAP; carries associations and authorization; never consumed by another CDS;
  - `P` application-specific consumption — almost a `C`, but for one specific application (a report, an ALV, one app screen, e.g. the batch adjustment report); may hold business data; a second consumer turns it into a `C`; never consumed by another CDS;
  - `VH` value help;
  - `A` access control — mandatory for `C` (except `_CFG` customizing views, which use `@AccessControl.authorizationCheck: #NOT_REQUIRED` and get no DCL), optional for `P` (when its data needs an authorization check), same entity name (`ZNX4SC_CONFERENCE_ORDER` → `ZNX4SA_CONFERENCE_ORDER`); other layers get no DCL;
  - views over customizing tables end in `_CFG` (`ZNX4SC_PLANT_CFG`); a `_CFG` view may read its customizing table directly, with no `B` underneath (`ZNX4SC_PLANT_CFG` as `select from znx4st0001`). Create a `ZNX4SB_..._CFG` only when it is needed: another CDS has to read or associate that table (a `C`/`P` is never consumed by another CDS), or the same technical filter/naming would be repeated in several views. Do not duplicate every customizing table as `B` + `C`.
- **Exceptions:** existing objects (`ZNEXT4SCDS_*`, `ZNXTCKSCDS_*`, `ZRDWMSDDL_*`) keep their names. Overrides RW-NAM-001 and RW-NAM-006 inside these packages.
- **Origin:** Team decision (Luiz), 2026-11-23, Next4S product standard (handwritten layer sketch). Checked in Simple Lab "Novo" (`S4H/050`): no `ZNX4S*` CDS exists yet; the pattern applies to new objects. `P` layer and `_CFG` suffix from the Next4S Confluence (NX4S *ABAP Namespace*, *Configurações*), 2026-11-25. `P` redefined as application-specific consumption and app state moved to `S`: team correction (Luiz), 2026-11-26. `B` optional under `_CFG` views and no DCL for `_CFG` views: team decisions (Luiz), 2026-11-26.
- **Status:** Confirmed.

### RW-NAM-010 — Next4S platform namespace `ZNX4S`
- **Level:** Mandatory
- **Rule:** Every new Next4S platform object is named `ZNX4S` + object abbreviation + description or four-digit sequential, and lives in the package of its type:
  - packages: `ZNEXT4S_ERP_ADDON` (S/4HANA: RFC, classes, CDS); EWM: `ZNEXT4S_DICTIONARY` (tables, search helps, domains, data elements, structures, table types, transactions, maintenance views, authorization objects), `ZNEXT4S_CODE` (programs, classes, interfaces, includes, function groups, enhancement spots), `ZNEXT4S_VIEW` (CDS), `ZNEXT4S_API` (Gateway services, MPC/DPC);
  - `DE` + description (data element), `DO` + description of the DE (domain), `S` + seq (structure), line type + `_TAB` (table type), `T` + seq (customizing table), `_` + description (transactional table, ≤ 16 chars: `ZNX4S_CONF_HDR`), `SH` + seq (search help), `OB` + 3-digit seq (authorization object), `CL_` + description (class), `_<DESCRIPTION>_SRV` (Gateway service), `CONFIG` + seq (customizing transaction), `RF` + conference scenario (RF transaction), `TR` + seq (transaction), `PR` + seq (program), `MIG` + seq (migration program), `MC` + seq (message class), `CLT` + seq (view cluster), `SF` + seq (Smart Form), CDS per RW-NAM-009;
  - descriptions are the technical names of the Next4S glossary (`CONFERENCE_ORDER`, `CONFERENCE_SCENARIO`, `PLANT`, `STORAGE_LOCATION`, `HANDLING_UNIT`, …).
- **Exceptions:** object types not in Confluence (interfaces, function groups, includes, enhancement spots, exception classes, MPC/DPC classes) follow RW-NAM-001. Legacy CheckSpot packages keep `ZNXTCKS*` for non-CDS objects. Overrides RW-NAM-001 and RW-NAM-005 inside the platform packages.
- **Origin:** Next4S Confluence, space NX4S (*ABAP Namespace*, *Naming Conventions*, *Configurações*, *Ordem de Conferência*, *Material*, *Lote*, *Unidade Comercial*), 2026-11-25.
- **Status:** Confirmed.

---

## Types and DDIC

### RW-TYP-001 — Prefer DDIC types over local types
- **Level:** Recommended
- **Rule:** Prefer structures and table types created in the DDIC (SE11/ADT) over local `TYPES`. Local types are acceptable when the user asks for them or when the type is a private implementation detail of a single class.
- **Rationale:** Team habit; DDIC types are reusable across classes, OData/SEGW, ALV and function modules. Growth of the DDIC is accepted.
- **Origin:** Interview, 2026-10-15.
- **Status:** Confirmed (preference, not a rule).

---

## Database access

### RW-SQL-001 — Modern Open SQL syntax
- **Level:** Mandatory (new code)
- **Rule:** Use strict modern syntax: comma-separated field lists, `@` host variables, `INTO` as the last clause.
- **Origin:** Interview, 2026-10-15.
- **Status:** Confirmed.

### RW-SQL-002 — SELECT layout
- **Level:** Mandatory
- **Rule:** Keep the statement "horizontal": `FROM` and `WHERE` on the first line, each further condition on its own line starting with `AND`/`OR` aligned under the first condition, `INTO` on the last line. Joins follow the same alignment for `ON`/`AND`.
- **Correct:**
  ```abap
  SELECT SINGLE * FROM zcomt0001 WHERE company_code         = @entry-company_code
                                   AND year_month           = @entry-year_month
                                   AND trade_representative = @entry-trade_representative
                                  INTO @DATA(header).
  ```
- **Incorrect:**
  ```abap
  " AND at the end of the line
  SELECT * FROM lips INTO TABLE @DATA(items) WHERE vbeln = @delivery AND
                                                   werks = @plant.

  " fully vertical
  SELECT *
    FROM makt
    INTO TABLE @DATA(descriptions)
    WHERE matnr = @material
      AND spras = @sy-langu.
  ```
- **Origin:** Interview, 2026-10-15. Reference implementation: `ZCOMCL_ADD_ENTRY` (Summit).
- **Status:** Confirmed.

### RW-SQL-003 — `SELECT *` versus field list
- **Level:** Recommended
- **Rule:**
  - `SELECT *` is acceptable when the target is a declared variable typed by the table (e.g. attribute `DATA sales_orders TYPE TABLE OF vbak`).
  - Use an explicit field list with inline declaration (`INTO TABLE @DATA(...)`) for local, ad-hoc reads.
  - Use an explicit field list whenever performance matters (large volumes, wide tables, loops).
- **Origin:** Interview, 2026-10-15.
- **Status:** Confirmed. Exception: RW-SQL-005.

### RW-SQL-005 — Field list on S/4 compatibility views
- **Level:** Mandatory (exception to RW-SQL-003)
- **Rule:** Never `SELECT *` on tables replaced by compatibility views in S/4HANA (e.g. `MARD`, `MARC` stock fields, `MCHB`, `MSKA`, `MBEW`, `MKPF`, `MSEG`). Use an explicit field list or the standard CDS equivalent (e.g. `I_MaterialStock`).
- **Rationale:** these reads are computed from `MATDOC`/`ACDOCA` at runtime; cost grows with document volume.
- **Origin:** Interview, 2026-10-15 (proposed by analysis F-09).
- **Status:** Confirmed.

### RW-SQL-004 — Prefer CDS over chains of SELECTs
- **Level:** Recommended
- **Rule:** When data from several tables must be combined, model it in a CDS view and read the view from ABAP, instead of several SELECTs merged in memory by a "build" routine.
- **Origin:** Interview, 2026-10-15. Corroborated by `ZCOMCL_*` reading `ZCOMDDL_*` views.
- **Status:** Confirmed.

---

## CDS

### RW-CDS-001 — Use `DEFINE VIEW ENTITY`
- **Level:** Contextual (release ≥ ABAP 7.55 / S/4HANA 2020)
- **Rule:** New CDS views use `define view entity` with SAP standard annotations. Do not create new `define view` + `@AbapCatalog.sqlViewName` objects.
- **Exception:** Existing CheckSpot and Material Solution objects use classic DDIC-based views because those products support older releases; keep that model when maintaining them.
- **Origin:** Interview, 2026-10-15.
- **Status:** Confirmed.

### RW-CDS-002 — Standard CDS first, custom on top of SAP bases
- **Level:** Mandatory
- **Rule:**
  1. Before creating a CDS, search for a released standard view (`I_*`, release contract C1) that covers the need, preferring the ones SAP recommends.
  2. If a custom view is needed, build it on top of SAP standard views whenever possible, not on raw tables.
  3. Only when no standard base exists, create the view from tables following SAP VDM conventions: `ZI_`/`ZC_`/`ZR_` names (RW-NAM-006) and business field names in English in UpperCamelCase, as SAP does (`matnr as Material`, `werks as Plant`, `maktx as MaterialName`).
- **Origin:** Interview, 2026-10-15. Existing custom views over raw tables (`ZCOMDDL_*`) are accepted legacy, not the target.
- **Status:** Confirmed.

### RW-CDS-003 — Cast to data elements
- **Level:** Recommended
- **Rule:** Whenever an element is calculated, a literal, or comes from a source with a generic/technical type, `cast` it to the appropriate data element (standard or Z) so the view inherits the correct type, labels and F4 from the DDIC.
  ```abap
  cast( concat_with_space( Supplier.name1, Supplier.name2, 1 ) as zcomde_trade_represent_name ) as TradeRepresentativeName,
  cast( '' as zcomde_nfe )                                                                        as NfeNumber,
  ```
- **Avoid:** casting to built-in types (`abap.dec`, `abap.char`) when a suitable data element exists; leave built-in casts for intermediate calculations.
- **Origin:** Interview, 2026-10-15. Examples in `ZCOMDDL_COMMISSION_HEADER`, `ZCOMDDL_COMMISSION_REPRES`.
- **Status:** Confirmed.

### RW-RAP-001 — RAP follows SAP practices
- **Level:** Contextual
- **Rule:** Redware has no RAP reference implementation yet. For RAP development follow SAP's official guidance (ABAP RESTful Application Programming Model documentation, VDM naming `ZR_`/`ZC_`/`ZI_`, behavior definition/implementation conventions), combined with the Redware naming and coding rules in this file.
- **Origin:** Interview, 2026-10-15.
- **Status:** Confirmed; to be revisited when Redware RAP examples exist.

---

## OData (SEGW)

### RW-ODT-001 — Rename SEGW-generated classes
- **Level:** Mandatory
- **Rule:** When generating runtime artifacts in SEGW, do not accept the default class names (`ZCL_Z<project>_MPC`, `_MPC_EXT`, `_DPC`, `_DPC_EXT`). Rename them in the generation dialog to the environment pattern (RW-NAM-001), e.g. `ZCL_ZFI_FLUXO_CAIXA_DPC_EXT` → `ZFICL_FLUXO_CAIXA_DPC_EXT` or `ZCLFI_FLUXO_CAIXA_DPC_EXT`. Reference: `ZCOMCL_COMMISSIONS_DPC_EXT`.
- **If already generated with default names:** instruct the user to delete the generated classes and regenerate them with the correct names (no further development on top of the default names).
- **Origin:** Interview, 2026-10-15. Counter-example: `ZCL_ZFI_FLUXO_CAIXA_DPC_EXT` (Summit).
- **Status:** Confirmed.

### RW-ODT-002 — DPC_EXT structure
- **Level:** Recommended
- **Reference:** `ZCL_ZMCP_FIP_DPC_EXT` (Bruning) — structure only; its class name and `GET_ENTITYSET` naming are deviations.
- **Rule:**
  - The DPC_EXT is thin: it reads the request, calls an action/query class and maps the result. No business logic.
  - Deep create/actions dispatch with `CASE io_tech_request_context->get_entity_set_name( )`; `WHEN OTHERS` raises `/iwbep/cx_mgw_tech_exception=>internal_error`.
  - Unexpected errors: `CATCH cx_root INTO DATA(unexpected_error)` re-raised as `/iwbep/cx_mgw_tech_exception` with `previous = unexpected_error`. Never leave an empty `CATCH`.
  - Messages: private `send_logs_to_front( entity_type msgs )` — lazy `mo_context->get_message_container( )`, sort + delete duplicates, `add_messages_from_bapi( iv_entity_type … iv_add_to_response_header = abap_true )`.
  - Business errors: private `raise_business_error( )` raising `/iwbep/cx_mgw_busi_exception` with `textid = business_error_unlimited`, the E/A texts joined by ` | ` and the message container.
  - The DPC_EXT owns the LUW (RW-LUW-001): commit/rollback after the action class returns.
  - Entity sets: validate mandatory filters, support `$inlinecount`, and push filters/paging to the database (CDS + `UP TO`/`OFFSET`) when volumes are large; `/iwbep/cl_mgw_data_util=>paging` in memory only for small result sets.
  - Business classes never raise `/iwbep/*` exceptions; they return `bapiret2_t` or raise `ZCX_*` (RW-ERR-001).
- **Origin:** Interview, 2026-10-15 (FIP service, Luiz & Lucas).
- **Status:** Confirmed.

---

## Modern ABAP syntax

### RW-SYN-001 — Fill structures with `VALUE #( )`
- **Level:** Recommended
- **Rule:** Build structures and table lines with `VALUE #( )`, one component per line, `=` aligned; use `COND #`/`SWITCH #` inline for conditional values.
  ```abap
  commission_item = VALUE #( company_code = entry-company_code
                             year_month   = entry-year_month
                             item         = COND #( WHEN entry-item IS NOT INITIAL THEN entry-item ELSE last_item + 1 )
                             posting_date = sy-datum ).
  ```
- **Origin:** Interview, 2026-10-15 (`ZCOMCL_ADD_ENTRY`).
- **Status:** Confirmed.

### RW-SYN-002 — Table expressions instead of `READ TABLE`
- **Level:** Recommended
- **Rule:** Read single lines with table expressions inside `TRY … CATCH cx_sy_itab_line_not_found`; use `line_exists( )` for existence checks. Avoid `READ TABLE … WITH KEY` in new code.
  ```abap
  TRY.
      DATA(success) = bapi_return[ type = 'S' id = '06' number = '017' ].
    CATCH cx_sy_itab_line_not_found.
      APPEND LINES OF bapi_return TO messages.
  ENDTRY.
  ```
- **Origin:** Interview, 2026-10-15 (`ZCOMCL_CREATE_PURCHASE_ORDER`).
- **Status:** Confirmed.

### RW-SYN-003 — Guard clauses with `IF … RETURN`
- **Level:** Recommended
- **Rule:** Exit early with `IF <condition>. RETURN. ENDIF.` Do not use `CHECK` in new code; existing `CHECK` statements are legacy and need not be rewritten unless the method is being refactored.
- **Origin:** Interview, 2026-10-15.
- **Status:** Confirmed.

---

## Object orientation and architecture

### RW-OO-001 — Action class pattern
- **Level:** Recommended
- **Rule:** A business operation is implemented as one class named after the action (`<prefix>CL_CREATE_PURCHASE_ORDER`, `<prefix>CL_ADD_ENTRY`), with:
  - a constructor receiving the input;
  - private steps such as `setup`, `map_data`, `call_bapi`, `update_*`;
  - one public verb method (`create`, `handle`, `execute`) returning `bapiret2_t`.
- **Constructor:** loading/validating in the constructor (`setup( )`) or starting the work in the public method are both accepted.
- **Origin:** Interview, 2026-10-15. Corroborated in 2 systems and 3+ authors (`ZCOMCL_ADD_ENTRY`, `ZCOMCL_CREATE_PURCHASE_ORDER`, `ZCOMCL_CREATE_PURCHASE_REQ`, `ZNXTCKSCL_STOCK_MATERIAL`, `ZRDWMSCL_GET_MATERIAL_DATA`).
- **Status:** Confirmed.

### RW-OO-003 — Always qualify attributes with `me->`
- **Level:** Mandatory
- **Rule:** Instance attributes and instance methods are always accessed through `me->` (`me->entry`, `me->setup( )`).
- **Origin:** Interview, 2026-10-15. Observed in 100% of analysed classes.
- **Status:** Confirmed.

### RW-OO-002 — Method size
- **Level:** Recommended
- **Rule:** One responsibility per method, ideally fitting one screen (~50 lines). Above that, the agent suggests extraction but does not force it. No hard limit.
- **Origin:** Interview, 2026-10-15. `ZCOMCL_COMMISSIONS_HANDLER` (≈1,200 lines, methods up to ~200 lines) acknowledged as too large.
- **Status:** Confirmed.

### RW-LUW-001 — The caller owns the LUW
- **Level:** Recommended
- **Rule:** Action classes do not issue `COMMIT WORK` or `ROLLBACK WORK`. The orchestrator (OData DPC, report, job) decides when to commit (`BAPI_TRANSACTION_COMMIT` / `COMMIT WORK AND WAIT`) or roll back.
- **Rationale:** A `ROLLBACK` inside a reusable class also discards the caller's pending changes; a `COMMIT` prevents composing actions in one LUW.
- **Origin:** Interview, 2026-10-15.
- **Status:** Confirmed and reconfirmed (2026-10-15) after `ZMCPCL_CARD_EXPENSES`, which commits internally and is therefore a deviation to fix. In an OData service the DPC_EXT is the caller that commits.

### RW-LUW-002 — No `WAIT UP TO` to wait for data
- **Level:** Forbidden
- **Rule:** Do not use `WAIT UP TO n SECONDS` (alone or in a retry loop) to wait for data written by a previous step. Use `COMMIT WORK AND WAIT` / `BAPI_TRANSACTION_COMMIT` with `wait = abap_true`, or pass the result directly between steps.
- **Exception:** Only with explicit approval, documented in the code.
- **Origin:** Interview, 2026-10-15. Found in `ZCOMCL_CREATE_PURCHASE_ORDER` and `ZNXTCKSCL_BDSET_0001_DLV`.
- **Status:** Confirmed.

### RW-CFG-001 — No hard-coded organisational values
- **Level:** Forbidden
- **Rule:** Customer/organisation-dependent values (plant, purchasing org/group, company code, material, tax code, document type, currency, G/L accounts, business place…) must not be literals or `CONSTANTS`. They come from:
  - a Z customizing table maintained via SM30 (default); or
  - `TVARVC` (STVARV) for simple parameters such as a list of company codes or accounts.
  Literals/constants are acceptable only for stable technical values defined by the process itself.
- **Origin:** Interview, 2026-10-15. Found in `ZCOMCL_CREATE_PURCHASE_ORDER` / `_REQ` mapping and `ZMCPCL_CARD_EXPENSES` constants (Bruning).
- **Status:** Confirmed.

---

## Reports and ALV

### RW-ALV-001 — ALV reports follow the Redware ALV template
- **Level:** Mandatory
- **Reference:** skill template `plugins/redware-abap/skills/redware-abap-development/assets/templates/alv_report.abap`, derived from the team's demo report `ZRDWCPDDEMO0001` (original kept locally in `samples/`, not versioned). The original SELECTs predate RW-SQL-001/002; the template uses the modern layout.
- **Rule:** An ALV report contains:
  - the standard header comment block (project, module, report, description, execution mode, author/date, modifications);
  - selection screen block `b1` for selection criteria and block `b2` for the layout variant (`p_layout` with F4 via `REUSE_ALV_VARIANT_F4`);
  - `START-OF-SELECTION`: `get_data` → `build`; then `CALL SCREEN 9001`, or `MESSAGE s064(ab)` when there is no data;
  - output table typed by a DDIC structure; field catalog from `LVC_FIELDCATALOG_MERGE` on that structure, then field adjustments (hotspot, tech…);
  - screen 9001 with PF-STATUS `PF9001` and title `T9001`; PBO module creates `cl_gui_docking_container` + `cl_gui_alv_grid` once (`set_table_for_first_display` with layout, sort, variant, `i_save = 'A'`), later calls only refresh;
  - events (hotspot, etc.) handled by a local event class;
  - refresh keeps the scroll position (`get_scroll_info_via_id` / `set_scroll_info_via_id`);
  - `ok_code` cleared in every `CASE` branch.
- **Origin:** Interview, 2026-10-15 ("padrão de ALV seguir sempre esse").
- **Status:** Confirmed.

### RW-ALV-002 — Simple ALV with FORM, complex ALV with classes
- **Level:** Mandatory
- **Rule:**
  - **Simple ALV** (read-only list, few events): steps as `FORM` routines, as in the template.
  - **Complex ALV** (editable grid, several screens/events, business processing, reuse): steps as methods of a local class, or a global class when reused elsewhere.
- **Complexity criterion:** an ALV is complex when any of these applies: editable cells, more than one grid/screen, toolbar buttons that change data, or business logic beyond read-and-display.
- **Note:** deliberate deviation from Clean ABAP, which treats `FORM` as obsolete.
- **Origin:** Interview, 2026-10-15.
- **Status:** Confirmed.

### RW-DYN-001 — Module pool structure
- **Level:** Recommended
- **Rule:**
  - Includes use the SAP default names generated by SE80: `<prog>TOP`, `<prog>O01` (PBO), `<prog>I01` (PAI), `<prog>F01` (FORMs). If the target environment already uses another scheme, follow it (RW-NAM-001).
  - Business logic lives in global classes; PBO/PAI modules and FORMs only orchestrate screen flow.
  - One global screen work area typed by a DDIC structure (e.g. `screen_field`).
- **Origin:** Interview, 2026-10-15. Products use `_TOP/_PBO/_PAI/_FORM` (`ZSWMSRCPPR0001`, `ZNXTCKSPR0001`) — keep that when maintaining them.
- **Status:** Confirmed.

### RW-RF-001 — RF messages
- **Level:** Contextual
- **Rule:** In RF (handheld) transactions, display messages with `ZSLAB_RF_MESSAGE`, always passing a message class and number (no literal texts in `i_msgv*`).
  1. If the function is not available in the customer system, recommend installing the package that delivers it (`ZSIMPLE_LAB`, function group `ZSWMS_RF_UTILITIES`).
  2. Only if that is not possible, create an equivalent function module or message screen with the environment prefix (RW-NAM-001).
- **Origin:** Interview, 2026-10-15 (`ZSWMSRCPPR0001`).
- **Status:** Confirmed.

### RW-RF-002 — Product RF architecture is for products only
- **Level:** Contextual
- **Rule:** The product RF architecture (field behaviour from customizing, strategy classes implementing a screen-control interface such as `ZSWMSRCPINT_HANDHELD_SC`, BAdI hooks) is used in Redware/Next4S products. RF collectors built as customer project gaps may be simpler: module pool + global classes for logic (RW-DYN-001), messages via RW-RF-001.
- **Origin:** Interview, 2026-10-15.
- **Status:** Confirmed.

---

## Messages and errors

### RW-MSG-001 — Build messages with `get_bapiret2`
- **Level:** Recommended (the text comment is Mandatory)
- **Rule:** Each project/product has a utilities class (`<prefix>CL_UTILITIES`) with a static `get_bapiret2( id number type var1..var4 )` returning `bapiret2`. Messages are appended to a `bapiret2_t`. Literal message class and type are acceptable.
- **Mandatory:** wherever a message number is written (`get_bapiret2`, `MESSAGE`, `VALUE bapiret2( … )`), put the SE91 text as a `"` comment right after the number. This replaces constants for message numbers.
  ```abap
  APPEND zcomcl_utilities=>get_bapiret2( id     = 'ZCOMM'
                                         number = '010' "Empresa &1 não encontrada.
                                         type   = 'E'
                                         var1   = |{ entry-company_code }| ) TO messages.
  ```
- **Note:** The utilities class is created per project with the environment prefix (RW-NAM-001); never reuse a product's utilities class in a customer project.
- **Origin:** Interview, 2026-10-15 (`ZCOMCL_UTILITIES`, `ZNXTCKSCL_ABAP_UTILITIES`).
- **Status:** Confirmed.

### RW-ERR-001 — `bapiret2_t` at the boundary, exceptions inside
- **Level:** Recommended
- **Rule:**
  - Classes called by OData, reports or jobs (action classes, RW-OO-001) return `bapiret2_t`.
  - Internal, reusable methods signal errors with a class-based exception (`ZCX_*`, T100-based message), not by filling message tables.
  - The boundary class catches the exception and converts it to `bapiret2` (via `get_bapiret2`).
- **Origin:** Interview, 2026-10-15.
- **Status:** Confirmed.

### RW-ERR-002 — Exception classes follow SAP guidance
- **Level:** Recommended
- **Rule:** Redware has no own exception-class pattern. Create `ZCX_*`-style classes (name per RW-NAM-001) following SAP recommendations: inherit from `CX_STATIC_CHECK` (or `CX_DYNAMIC_CHECK`/`CX_NO_CHECK` when justified), implement `IF_T100_MESSAGE`/`IF_T100_DYN_MSG` with texts from a message class, pass `previous` when wrapping.
- **Origin:** Interview, 2026-10-15.
- **Status:** Confirmed.

---

## Enhancements

### RW-ENH-001 — Enhancement and BAdI implementation naming
- **Level:** Recommended
- **Rule:** Enhancement implementations follow the environment pattern (RW-NAM-001). Without one, name BAdI implementations with the module first and the BAdI name: `Z<module>_<badi_name>` (e.g. `ZSD_BADI_SD_SALES`); the implementing class follows the class pattern of the environment.
- **Origin:** Interview, 2026-10-15. No code analysed yet (EWM examples available if needed).
- **Status:** Confirmed; to be revisited with examples.

---

## Testing

### RW-TST-001 — ABAP Unit not required
- **Level:** Contextual
- **Rule:** The team does not write ABAP Unit tests today. The agent does not create test classes unless the user asks; when asked, follow SAP ABAP Unit practices (test doubles via interfaces, `FOR TESTING`, risk level/duration).
- **Origin:** Interview, 2026-10-15.
- **Status:** Confirmed.

---

## General

### RW-GEN-001 — Clean ABAP as fallback
- **Level:** Mandatory
- **Rule:** When no Redware rule covers a situation, follow the SAP Clean ABAP style guide, respecting the release of the target system.
- **Origin:** Interview, 2026-10-15.
- **Status:** Confirmed.

---

### RW-GEN-002 — Develop in English
- **Level:** Mandatory
- **Rule:** All identifiers (objects, classes, methods, variables, parameters, types, CDS elements, DDIC objects) are in English.
- **Origin:** Interview, 2026-10-15.
- **Status:** Confirmed.

### RW-GEN-003 — Customer workbook overrides this skill
- **Level:** Mandatory
- **Rule:**
  - At the start of a development task for a customer, ask whether the customer has its own development workbook (padrões de desenvolvimento), unless already known.
  - If it does, the workbook prevails. Ask for the customer-specific skill or for the workbook (PDF) and use it as the primary reference. This skill applies only to topics the workbook does not cover.
  - Known customers with a workbook: **Cimed**, **O Boticário**, **John Deere**. For Cimed, ask for the Cimed skill or the Cimed workbook PDF before writing code.
- **Origin:** Interview, 2026-10-15.
- **Status:** Confirmed.

### RW-DOC-001 — Comments only when the logic needs them
- **Level:** Recommended
- **Rule:** Code must explain itself through names and small methods. Write comments only for genuinely complex business rules (explain *why*, not *what*). Exceptions: the message text comment (RW-MSG-001) and the program header block of reports (RW-ALV-001).
- **Language:** comments are written in Portuguese (identifiers stay in English, RW-GEN-002).
- **Example of justified comments:** `ZCOMCL_COMMISSIONS_HANDLER` (clearing chains, discount/return rules).
- **Origin:** Interview, 2026-10-15.
- **Status:** Confirmed.

### RW-TXT-001 — User-facing texts in Portuguese
- **Level:** Contextual
- **Rule:** Texts shown to users (ALV column headings, titles, selection texts, text elements, message texts, data element labels) are in Portuguese, kept in translatable repository texts (text elements, message classes, data elements), not literals. Customers that require translation are the exception. CDS `@EndUserText.label` has at most 40 characters (annotation type `String(40)`; longer values are cut and activation warns): abbreviate instead.
- **Origin:** Interview, 2026-10-15. 40-character CDS label limit: found when activating Next4S views in Simple Lab `S4H/050` (four labels over the limit), team decision (Luiz), 2026-11-26.
- **Status:** Confirmed.

## Open questions

| ID | Topic | Notes |
|---|---|---|
| — | No open questions at the moment. | |
