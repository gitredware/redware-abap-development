# Code Analysis Log

Evidence gathered from real Redware code. Findings here are **not rules** until promoted to [decisions.md](decisions.md).

Classification of findings: *Intentional pattern* · *Recurring pattern (unconfirmed)* · *Legacy* · *Possible anti-pattern* · *Contextual exception*.

## Systems analysed

| System | Release | Access |
|---|---|---|
| Redware S4H/100 | S/4HANA 2021 (SAP_BASIS 756 SP02) | `sap-mcp`, env `redware-s4h-100` (read only) |
| Summit DS4/100 | S/4HANA 2023 (SAP_BASIS 758, S4CORE 108) | `abap-assistant-summit-ds4-100` (read only) |

Package contents are listed with `SELECT … FROM tadir WHERE devclass = '<pkg>' AND pgmid = 'R3TR'`.

## Round 1 — 2026-10-15

### Packages

| Package | System | Nature | Objects |
|---|---|---|---|
| `ZNEXT4S_CHECKSPOT` | S4H | Next4S product | 56 CLAS, 13 INTF, 12 PROG, 26 DDLS, 22 FUGR, 68 TABL, 30 TTYP |
| `ZNEXT4S_CHECKSPOT_BDSET` | S4H | Next4S product (BAdI set) | 5 CLAS |
| `ZRDW_MATERIAL_SOLUTION` | S4H | Redware product | 44 CLAS, 2 INTF, 7 PROG, 31 DDLS, 64 FUGR, 125 TABL, 67 TTYP |
| `Z_COMISSOES` | DS4 | Customer project (Summit) | 13 CLAS, 14 DDLS, 9 VIEW, 13 TABL, 10 TTYP, SEGW service, UI5 app |

### Objects read

| Object | Package | Author |
|---|---|---|
| `ZRDWMSCL_GET_MATERIAL_DATA` | ZRDW_MATERIAL_SOLUTION | SIMPLEWMS |
| `ZNXTCKSCL_STOCK_MATERIAL` | ZNEXT4S_CHECKSPOT | REDWARE |
| `ZNXTCKSCL_BDSET_0001_DLV` | ZNEXT4S_CHECKSPOT_BDSET | REDWARE |
| `ZCOMCL_ADD_ENTRY` | Z_COMISSOES | RED_EDUARDO |
| `ZCOMCL_UTILITIES` | Z_COMISSOES | RED_EDUARDO |
| `ZCOMCL_CREATE_PURCHASE_ORDER` | Z_COMISSOES | RED_EDUARDO |
| `ZCOMCL_CREATE_PURCHASE_REQ` | Z_COMISSOES | RED_EDUARDO |
| `ZCOMCL_COMMISSIONS_HANDLER` (main + local types, partial) | Z_COMISSOES | RED_EDUARDO |
| `ZCOMDDL_COMMISSION_HEADER` (DDLS) | Z_COMISSOES | RED_EDUARDO |

Sample bias: all `Z_COMISSOES` objects have one author.

### Findings

| # | Finding | Evidence | Classification | Outcome |
|---|---|---|---|---|
| F-01 | No Hungarian notation in variables, attributes, parameters | All 7 classes | Intentional | → RW-NAM-003 |
| F-02 | `RETURNING VALUE(return)` | All 7 classes | Intentional | → RW-NAM-007 |
| F-03 | `me->` on every attribute access | All 7 classes | Intentional | → RW-OO-003 |
| F-04 | Action class: constructor → `setup` → `map_data` → `call_bapi` → verb returning `bapiret2_t` | ZCOM ×3, CheckSpot, Material Solution | Intentional | → RW-OO-001 |
| F-05 | Messages via `<prefix>CL_UTILITIES=>get_bapiret2` with text comment | ZCOM (all), `ZNXTCKSCL_ABAP_UTILITIES` | Intentional | → RW-MSG-001 |
| F-06 | SELECT: `AND` aligned on new line, `INTO @` last | ZCOM (all) | Intentional | → RW-SQL-002 |
| F-07 | SELECT: `AND` at end of line | `ZNXTCKSCL_BDSET_0001_DLV` | Legacy | Contradicts RW-SQL-002 |
| F-08 | Old SQL syntax (no `@`, `INTO` before `FROM`) | `ZRDWMSCL_GET_MATERIAL_DATA` | Legacy | Contradicts RW-SQL-001 |
| F-09 | `SELECT *` on `MARD`, `MBEW` (S/4 compatibility views) | `ZRDWMSCL_GET_MATERIAL_DATA` | Anti-pattern | → RW-SQL-005 |
| F-10 | FAE always guarded by `IS NOT INITIAL` | `ZRDWMSCL_GET_MATERIAL_DATA`, handler | Intentional (SAP best practice) | Keep |
| F-11 | `WAIT UP TO 1 SECONDS` (inside `DO 8 TIMES` retry) | `ZCOMCL_CREATE_PURCHASE_ORDER`, `ZNXTCKSCL_BDSET_0001_DLV` | Anti-pattern | → RW-LUW-002 |
| F-12 | `COMMIT`/`ROLLBACK` inside action classes | `ZCOMCL_CREATE_PURCHASE_*`, `ZCOMCL_ADD_ENTRY`, `ZNXTCKSCL_STOCK_MATERIAL` | Legacy | → RW-LUW-001 |
| F-13 | Hard-coded plant, purch. org, material, tax code, currency | `ZCOMCL_CREATE_PURCHASE_*` | Anti-pattern | → RW-CFG-001 |
| F-14 | `c_` constants, `ty_`/`tt_` local types | `ZCOMCL_COMMISSIONS_HANDLER` | Intentional | → RW-NAM-004 |
| F-15 | Very large class/methods (≈1,200 lines, methods ≈200 lines) | `ZCOMCL_COMMISSIONS_HANDLER` | Anti-pattern | → RW-OO-002 |
| F-16 | Commented-out code left in place | `ZCOMCL_COMMISSIONS_HANDLER` | Possible anti-pattern | Not yet discussed |
| F-17 | Classic `define view` + `sqlViewName` on 2023 system | `ZCOMDDL_COMMISSION_HEADER` | Legacy | → RW-CDS-001 |
| F-18 | Comments explain business reasons (Portuguese) | `ZCOMCL_COMMISSIONS_HANDLER` | Recurring | Not yet discussed |
| F-19 | Interface prefix inconsistency `ZNXTCKSINT_*` vs `ZNXTCKSIF_*`; `ZNTCKSCL_UNASSIGN_HU` typo | CheckSpot TADIR | Inconsistency | Product naming, informational |
| F-20 | Modern constructs: `VALUE`, `COND`, `FOR`, `+=`, string templates `ALPHA = IN/OUT`, SELECT from internal table (`FROM @itab`) | ZCOM | Intentional | → RW-SYN-001/002 |

## Round 2 — 2026-10-15

### Inputs

| Source | Nature |
|---|---|
| `samples/alv_demo.txt` (`ZRDWCPDDEMO0001`) | Reference ALV report provided by the team ("always follow this ALV pattern") |
| Package `ZSIMPLE_RECEIPT` (S4H) | Former Simple WMS product (`ZSWMS*`), now Next4S. 47 CLAS, 12 INTF, 20 PROG, 24 FUGR, 70 TABL, 38 TTYP, 24 TRAN, 5 SSFO |

Objects read: `ZSWMSRCPPR0001` (RF module pool: main, `_TOP`, `_PBO`, `_PAI`, `_FORM` ≈1,400 lines), `ZSWMSRCPINT_HANDHELD_SC`, `ZSWMSRCPCL_HHSC_BATCH`.
Limitation: dynpro layouts and flow logic cannot be read through the MCP tools (no dynpro reader; `D020S` query rejected).

### ALV reference (`alv_demo.txt`)

| # | Finding | Classification |
|---|---|---|
| A-01 | Standard header comment block (project, module, report, description, execution mode, author/date, modifications) | Intentional |
| A-02 | `CALL SCREEN 9001` + `cl_gui_docking_container` + `cl_gui_alv_grid`; PBO module `build_alv` creates the grid once, then `refresh_table_display` | Intentional |
| A-03 | Output typed by DDIC structure; field catalog via `LVC_FIELDCATALOG_MERGE` on that structure, then adjustments (hotspot) | Intentional (matches RW-TYP-001) |
| A-04 | Selection screen in blocks: b1 selection options, b2 layout variant with `REUSE_ALV_VARIANT_F4`; `i_save = 'A'` | Intentional |
| A-05 | Flow `START-OF-SELECTION` → `get_data` → `build` → `CALL SCREEN` or message `s064(ab)` when empty | Intentional |
| A-06 | Local class `events` for `hotspot_click`; navigation with `SET PARAMETER ID` + `CALL TRANSACTION … AND SKIP FIRST SCREEN` | Intentional |
| A-07 | Refresh keeps scroll position (`get/set_scroll_info_via_id`) | Intentional |
| A-08 | PF-STATUS `PF9001`, title `T9001`; `ok_code` cleared in each branch | Intentional |
| A-09 | Logic in `FORM` routines | Conflict: FORM is obsolete in Clean ABAP — to decide |
| A-10 | SQL in old syntax with `AND` at line end | Legacy — contradicts RW-SQL-001/002 (user already flagged this SELECT as a bad example) |

### RF collector (`ZSWMSRCPPR0001`)

| # | Finding | Classification |
|---|---|---|
| R-01 | Module pool split into includes `<prog>_TOP`, `_PBO`, `_PAI`, `_FORM` (same in `ZNXTCKSPR0001/0002`); other authors use SAP default `TOP/O01/I01/F01` (`ZRDWMSMIG0001`) | Recurring — to confirm |
| R-02 | One transaction per entry screen (`ZSWMSRCPTR0001…13` → same program, dynpros 1001–1006) | Recurring |
| R-03 | Single global screen work area typed by DDIC structure (`screen_field TYPE zswmsrcps0012`) | Recurring |
| R-04 | RF keys: `F5` = OK, `F7` = BACK, `CLEAR`, `ENTER`; `ok_code` cleared per branch | Recurring |
| R-05 | Business logic in classes (`receipt_handheld`, `customizing`); module pool only orchestrates | Intentional (good practice) |
| R-06 | Field behaviour (visible/mandatory/check) driven by customizing + strategy classes implementing `ZSWMSRCPINT_HANDHELD_SC` (`output_handler`, `input_check`), instantiated dynamically, default `…HHSC_STANDARD` | Intentional — product architecture |
| R-07 | BAdI hooks (`GET BADI` / `CALL BADI`) at initialization, conversion, checks and finish | Intentional — product extensibility |
| R-08 | RF messages via `ZSLAB_RF_MESSAGE` (function group in package `ZSIMPLE_LAB`) | Product dependency — to decide for customer projects |
| R-09 | Duplicated blocks (`check_before_save` vs `check_material_section`) | Anti-pattern |
| R-10 | Message texts as literals in `i_msgv1` ('Doc.Recebimento bloqueado') instead of message class | Anti-pattern |
| R-11 | Obsolete statements: `DATA error(1)`, `SUBTRACT`, `CHECK`/`EXIT` in FORMs; `p_`/`c_` FORM parameters | Legacy |
| R-12 | Interface names `ZSWMSRCPINT_*` for product interfaces, `ZIF_BADI_*` for BAdI interfaces, exception `ZCX_RCP_*` | Recurring (product naming) |

## Round 3 — 2026-10-15

Objects read (Summit DS4): `ZCOMDDL_COMMISSION_COND_BASE`, `ZCOMDDL_COMMISSION_REPRES` (DDLS), `ZCOMCL_COMMISSIONS_DPC_EXT`, `ZCL_ZFI_FLUXO_CAIXA_DPC_EXT` (team-declared counter-example).

### CDS

| # | Finding | Evidence | Classification |
|---|---|---|---|
| C-01 | `define view entity` already in use | `COND_BASE`, `REPRES` | Intentional → RW-CDS-001 |
| C-02 | Source aliases with business names in UpperCamelCase (`Conditions`, `BillingDocument`, `CustomerToRepres`); elements aliased to English business names | all 3 views | Intentional → RW-CDS-002 |
| C-03 | Join conditions aligned on `and` | all 3 views | Recurring (consistent with RW-SQL-002) |
| C-04 | `@EndUserText.label` in Portuguese, `"<Project> - <description>"` | all 3 views | Recurring |
| C-05 | `@AccessControl.authorizationCheck: #NOT_REQUIRED` everywhere | all 3 views | To discuss: SAP recommends `#CHECK` + DCL for consumption views |
| C-06 | Literal condition types in `where` (`'ZCOA'`, `'ZCOB'`) | `COND_BASE`, `REPRES` | To discuss vs RW-CFG-001 |
| C-07 | Commented-out join conditions | `REPRES` | Possible anti-pattern |
| C-08 | Casts to Z data elements for computed fields | `HEADER`, `REPRES` | Intentional → RW-CDS-003 |

### OData DPC

| # | Finding | Evidence | Classification |
|---|---|---|---|
| O-01 | Thin DPC_EXT: delegates to action classes (`ZCOMCL_ADD_ENTRY`, `…CREATE_PURCHASE_*`) | `ZCOMCL_COMMISSIONS_DPC_EXT` | Intentional |
| O-02 | Generic action entity (`JsonActionSet`: `action`, `structure_name`, `json`) dispatched by `CASE action` | `ZCOMCL_COMMISSIONS_DPC_EXT` | Recurring — wait for Bruning examples |
| O-03 | Messages: `message_container->add_messages_from_bapi`, successes in custom header `custom_messages` (base64 JSON), `/iwbep/cx_mgw_busi_exception` when an `E` exists | `ZCOMCL_COMMISSIONS_DPC_EXT` | Recurring |
| O-04 | Generic entity set read from CDS with filter/sort/paging/count via utilities (`dynamic_get_data`) | `ZCOMCL_COMMISSIONS_DPC_EXT` | Recurring |
| O-05 | Empty `CATCH /iwbep/cx_mgw_*` around `super->` calls | both DPCs | Possible anti-pattern (swallows errors) |
| O-06 | Default SEGW class names `ZCL_Z<project>_*` | `ZCL_ZFI_FLUXO_CAIXA_DPC_EXT` | Anti-pattern → RW-ODT-001 |
| O-07 | Hard-coded mock data gated by `sy-uname = '<developer>'` | `ZCL_ZFI_FLUXO_CAIXA_DPC_EXT` | Anti-pattern (test code in productive path) |
| O-08 | Large commented-out blocks, unused variables, Hungarian prefixes, `CALL METHOD` syntax | `ZCL_ZFI_FLUXO_CAIXA_DPC_EXT` | Anti-pattern / legacy |

## Round 4 — 2026-10-15

System: Bruning S4T/500 (SAP_BASIS 758, S4CORE 108 — S/4HANA 2023). Package `ZMCP` (author EGHYSIO): 4 SEGW services (FIP, PPP, SDP, USER_BLOCK), action classes, `ZMCPCL_UTILITIES`, config tables `ZMCPT0001/2`.
Team note: the FIP code reflects the latest discussion between Luiz and Lucas → closest to the target, still checked against the rules.

Objects read: `ZCL_ZMCP_FIP_DPC_EXT`, `ZMCPCL_CARD_EXPENSES`, `ZMCPCL_INTEREST_PENALTY`.

### `ZCL_ZMCP_FIP_DPC_EXT`

| # | Finding | Classification |
|---|---|---|
| B-01 | Default SEGW name `ZCL_ZMCP_FIP_*`, while sibling services in the same package use `ZMCPCL_PPP_*`, `ZMCPCL_SDP_*`, `ZMCPCL_USER_BLOCK_*` | Violates RW-ODT-001 |
| B-02 | Thin DPC: `create_deep_entity` dispatches with `CASE io_tech_request_context->get_entity_set_name( )` to an action class; `WHEN OTHERS` raises `/iwbep/cx_mgw_tech_exception` | Intentional — candidate rule |
| B-03 | Unexpected errors: `CATCH cx_root` re-raised as `/iwbep/cx_mgw_tech_exception` with `previous` | Intentional — candidate rule |
| B-04 | `send_logs_to_front`: lazy message container, sort + delete duplicates, `add_messages_from_bapi( iv_entity_type … iv_add_to_response_header = abap_true )` | Intentional — candidate rule (evolution of ZCOM version) |
| B-05 | `raise_business_error`: `business_error_unlimited` with E/A texts joined by ` \| ` and the message container | Intentional — candidate rule |
| B-06 | GET_ENTITYSET: required filter validated, `inlinecount` via `has_inlinecount( )`, paging with `/iwbep/cl_mgw_data_util=>paging` (in memory, after full read) | Recurring; in-memory paging is a performance concern for large sets |
| B-07 | GET_ENTITYSET uses Hungarian names (`lt_period`, `ls_filter`) and `READ TABLE … WITH KEY` | Violates RW-NAM-003 / RW-SYN-002 |
| B-08 | Business message as literal text (`'Informe data inicial e final…'`) | Violates RW-TXT-001 |

### `ZMCPCL_CARD_EXPENSES` (action class behind CardExpensesSet)

| # | Finding | Classification |
|---|---|---|
| B-10 | Constructor → `setup` with ordered validation steps and `has_errors( )` gates; `execute` posts only without errors and returns a summary | Strong example of RW-OO-001 |
| B-11 | All messages via `zmcpcl_utilities=>get_bapiret2` with SE91 text comment | Conforms RW-MSG-001 |
| B-12 | Modern syntax: `VALUE … BASE`, `REDUCE`, `xsdbool`, `VALUE #( itab[ … ] OPTIONAL )`, string functions, hashed/sorted tables | Intentional |
| B-13 | `BAPI_TRANSACTION_COMMIT`/`ROLLBACK` inside the action class | Conflicts with RW-LUW-001 |
| B-14 | Organisational constants: company code `'1100'`, document type, currency, counterpart account, business place | Conflicts with RW-CFG-001 (config tables `ZMCPT0001/2` already exist) |
| B-15 | Predicate/helper methods return `blank`, `error`, `balance_sheet`, `date` | Conflicts with RW-NAM-007 |
| B-16 | `execute` with both `EXPORTING messages` and `RETURNING` | Clean ABAP discourages mixing |
| B-17 | Field labels passed as literals (`'Transação'`, `'Cartão'`) into message variables | Conflicts with RW-TXT-001 |
| B-18 | Class not `FINAL`; chained `METHODS:` declarations | Minor |

### `ZMCPCL_INTEREST_PENALTY`

**Team verdict (2026-10-15): counter-example — do not follow this class's style.**

| # | Finding | Classification |
|---|---|---|
| B-20 | Full Hungarian notation (`it_`, `rt_`, `mv_`, `mr_`, `lo_`, `lx_`, `<ls_…>`) | Violates RW-NAM-003 |
| B-21 | Business class raises `/iwbep/cx_mgw_busi_exception` (couples logic to Gateway) | Conflicts with RW-ERR-001 |
| B-22 | Error texts as literals, not message class | Conflicts with RW-TXT-001 |
| B-23 | Configuration in `TVARVC` (STVARV) | To decide vs RW-CFG-001 |
| B-24 | Comment naming a person (“variante do Ricardo”) | Avoid personal names in code |
| B-25 | `SELECT` with all conditions on one line | Violates RW-SQL-002 |
