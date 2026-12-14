---
name: redware-abap-development
description: Redware's ABAP development standards for SAP S/4HANA (on-premise/private). Use when writing, reviewing, refactoring or explaining ABAP code or repository objects for Redware/Next4S projects - classes, reports, ALV, module pool/RF transactions, Open SQL, CDS views, SEGW/OData DPC classes, RAP, DDIC objects, BAdIs/enhancements, messages and exceptions. Covers naming in customer systems, product prefixes, customer workbooks, SQL layout and Redware architecture patterns.
---

# Redware ABAP Development

Redware's way of writing ABAP. Apply it to every ABAP artifact you create, change or review.
Answer the user in their language; code identifiers follow the rules below.

## 1. Before writing any code

Do these steps once per task, in order. Ask the user only for what you cannot find out yourself.

1. **Customer workbook.** Ask whether the customer has its own development workbook, unless already known.
   - Known customers with a workbook: **Cimed**, **O Boticário**, **John Deere**, **Klabin** (skill `klabin-abap-development`, plugin `redware-klabin`).
   - Listed customers: do not write code until you have the customer skill or the workbook PDF (for **Cimed** this is explicit).
   - Other customers: ask once per conversation/customer; if the user says there is none or does not know, continue with this skill and state that assumption.
   - Generic questions with no customer context (a syntax doubt, a snippet) do not need the workbook question.
   - When a workbook is provided, it overrides this skill; use this skill only for what the workbook does not cover.
2. **System release.** Identify the SAP_BASIS / S/4HANA release (e.g. `SELECT component, release FROM cvers`), or ask. Do not use syntax or features the release does not support.
3. **Package type.** Determine whether the target package belongs to a Redware/Next4S **product** or to a **customer project** (see [naming](references/naming.md), RW-NAM-002). Next4S platform packages use the `ZNX4S` namespace (RW-NAM-010) instead of step 4.
4. **Environment naming.** Before creating any repository object, inspect existing objects of the same type in the target package, then in other customer `Z*` packages, and copy their naming pattern (RW-NAM-001). Use SAP naming only if nothing exists.
   - Without system access: show the TADIR query, ask the user for the pattern, or continue with clearly marked assumed names (`assumed: ZMMCL_…`) that the user must confirm.

## 2. Rule priority

1. Customer workbook.
2. Redware rules (this skill and its references).
3. SAP recommendations (Clean ABAP, VDM, released APIs and CDS).
4. General development practices.

A convention never justifies incorrect code: security, data integrity, functional behaviour and release compatibility always come first. If a Redware rule conflicts with a correctness problem, say so and propose the correct solution.

Levels used in the references: **Mandatory**, **Recommended**, **Contextual**, **Forbidden**. Every rule has an ID (`RW-…`) for traceability.

## 3. Core rules (always apply)

- **English identifiers** for everything: objects, classes, methods, variables, CDS elements (RW-GEN-002).
- **No Hungarian notation** in variables, attributes, parameters, field symbols, references (`customer`, not `lv_customer`). Allowed: `c_` constants, `ty_`/`tt_` local types (RW-NAM-003/004).
- **Business names**: tables in plural, structures in singular, no `_line`/`_table` suffixes (RW-NAM-008).
- **`RETURNING VALUE(return)`** in every functional method (RW-NAM-007). **`me->`** on every instance attribute/method (RW-OO-003).
- **Product prefixes** (`ZNX4S`, `ZNXTCKS`, `ZNEXT4S`, `ZNXT`, `ZRDWMS`, `ZRDW`, `ZSWMS`, `ZSLAB`) only inside the product's package (RW-NAM-002).
- **Next4S platform namespace `ZNX4S`** for every new object, in the package of its type (`ZNEXT4S_DICTIONARY` / `_CODE` / `_VIEW` / `_API` on EWM, `ZNEXT4S_ERP_ADDON` on S/4HANA): `ZNX4SDE_`/`ZNX4SDO_` + description, `ZNX4SS0001` structure (+ `_TAB` table type), `ZNX4ST0001` customizing table, `ZNX4S_CONF_HDR` transactional table, `ZNX4SCL_` class, `ZNX4S_<OBJECT>_SRV` service, descriptions from the Next4S glossary (RW-NAM-010).
- **New CDS in `ZNEXT4S*` packages**: `ZNX4SB_` basic, `ZNX4SS_` system (user/system settings, app state), `ZNX4SI_` intermediate, `ZNX4SC_` consumption (final business view for apps and ABAP), `ZNX4SP_` application-specific consumption for one report, ALV or app, e.g. a batch adjustment report (`C` is shared, `P` serves one application; neither is consumed by another CDS), `ZNX4SVH_` value help, `ZNX4SA_` access control — names in UPPER_SNAKE_CASE, e.g. `ZNX4SC_CONFERENCE_ORDER` / `ZNX4SA_CONFERENCE_ORDER`; customizing views end in `_CFG`, need a `B` only when another CDS reads or associates the table, and get no DCL (`#NOT_REQUIRED`) (RW-NAM-009).
- **Modern Open SQL** with `@` and `INTO` last; `FROM … WHERE` on the first line, each `AND` on a new line aligned under the first condition (RW-SQL-001/002).
- **No hard-coded organisational values** (company code, plant, accounts, document types…): use a Z customizing table or STVARV (RW-CFG-001).
- **Action classes do not commit**; the caller (DPC_EXT, report, job) owns the LUW. **Never `WAIT UP TO`** to wait for data (RW-LUW-001/002).
- **Messages from a message class**, with the SE91 text as a `"` comment next to the number (RW-MSG-001). User-facing texts in Portuguese, in translatable texts; CDS `@EndUserText.label` at most 40 characters (RW-TXT-001).
- **Comments only for complex business rules**, written in Portuguese (RW-DOC-001).
- **Guard clauses** with `IF … RETURN`, not `CHECK`; table expressions instead of `READ TABLE` (RW-SYN-002/003).
- **SEGW**: never keep the generated `ZCL_Z<project>_*` class names (RW-ODT-001).
- Where no rule exists: **SAP Clean ABAP**, within the release limits (RW-GEN-001).

## 4. Read the reference for the task

Load only what the task needs.

| Task | Read |
|---|---|
| Creating any repository object, choosing names | [references/naming.md](references/naming.md) |
| Writing or reviewing any ABAP statement | [references/abap-style.md](references/abap-style.md) |
| Classes, interfaces, business operations, BAPIs, messages, exceptions, LUW, configuration | [references/classes.md](references/classes.md) |
| SELECT, joins, FOR ALL ENTRIES, DDIC types | [references/database.md](references/database.md) |
| CDS views, RAP | [references/cds.md](references/cds.md) |
| SEGW / OData V2 services, DPC_EXT | [references/odata.md](references/odata.md) |
| ALV reports | [references/reports-alv.md](references/reports-alv.md) |
| Module pool, dynpro, RF/handheld transactions | [references/dynpro-rf.md](references/dynpro-rf.md) |
| BAdI implementations, enhancements | [references/naming.md](references/naming.md) (RW-ENH-001) |

Templates to start from (replace every `$PLACEHOLDER$`):

- [assets/templates/action_class.abap](assets/templates/action_class.abap) — business operation class.
- [assets/templates/dpc_ext.abap](assets/templates/dpc_ext.abap) — SEGW DPC_EXT.
- [assets/templates/alv_report.abap](assets/templates/alv_report.abap) — simple ALV report.

## 5. Working with existing code

- Existing code is not automatically a standard. Products and older projects contain legacy patterns (old SQL syntax, `CHECK`, Hungarian notation, `WAIT UP TO`, hard-coded values).
- When **changing** an existing object, keep its local style where it would otherwise be mixed (e.g. existing `lv_` variables), but write new methods and objects with these rules. Do not reformat unrelated code.
- Keep public/protected method signatures of existing objects unless the user agrees to change them and the callers are adjusted (check with where-used).
- When **reviewing**, report deviations with the rule ID and a concrete fix; separate correctness problems from style.
- Product objects (CheckSpot, Material Solution, Simple WMS) built for older releases keep their classic CDS views and include naming when maintained.

## 6. Scope and compatibility

- Target: SAP S/4HANA on-premise / private edition (reference releases 2021–2023, SAP_BASIS 756–758).
- Not covered: ABAP Cloud / BTP ABAP Environment. Do not assume classic and ABAP Cloud are equivalent; if the user works in ABAP Cloud, say these rules were written for classic ABAP and check each one against released APIs.
- Do not invent SAP APIs, BAPIs, CDS views or function modules. If you cannot verify that an object exists in the target system, say so or check it there.
- No ABAP Unit test classes unless the user asks (RW-TST-001).
