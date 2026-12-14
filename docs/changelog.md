# Changelog

All changes to rules (`docs/decisions.md`) and to the skill (`plugins/redware-abap/`) are recorded here.
Format: date — change — rule IDs — reason.

## 2026-10-15 — Initial version

- Decision register created from the team interview and analysis of: Redware S4H (CheckSpot, Material Solution, Simple Receipt), Summit DS4 (`Z_COMISSOES`), Bruning S4T (`ZMCP`), ALV demo report.
- 44 rules confirmed: RW-NAM-001…008, RW-TYP-001, RW-SQL-001…005, RW-CDS-001…003, RW-RAP-001, RW-ODT-001/002, RW-SYN-001…003, RW-OO-001…003, RW-LUW-001/002, RW-CFG-001, RW-ALV-001/002, RW-DYN-001, RW-RF-001/002, RW-MSG-001, RW-ERR-001/002, RW-ENH-001, RW-TST-001, RW-GEN-001…003, RW-DOC-001, RW-TXT-001.
- Skill v0.1: `SKILL.md`, 8 references, 3 templates (ALV report, action class, DPC_EXT).

## 2026-10-15 — Skill v0.2 (after first validation run)

Driven by the with-skill agent's feedback (tests/results-2026-10-15.md):
- `SKILL.md` §1: workbook — listed customers block coding until the workbook/skill is provided; other customers continue with stated assumption (RW-GEN-003, clarification).
- `SKILL.md` §1: what to do when the system cannot be inspected — show the TADIR query, ask, or mark names as assumed (RW-NAM-001, clarification).
- `naming.md`: `c_` constants only for technical values (RW-NAM-004 ↔ RW-CFG-001); RW-NAM-007 applies to own methods, not framework signatures.
- `database.md`: clause-order example with join, `GROUP BY`, `ORDER BY`, `INTO`, `UP TO`.
- Templates: ALV hotspot without empty `CATCH`; DPC_EXT entity set wraps unexpected errors (RW-ODT-002 item 3).
No rule changed in substance.

## 2026-10-15 — Skill v0.3 (after blind validation run)

- `SKILL.md`: workbook question once per conversation/customer, not for generic snippets; keep existing method signatures unless the user agrees (where-used).
- `classes.md`: criterion Z table vs STVARV (RW-CFG-001); exception classes start with `ZCX_` (RW-ERR-002).
- `database.md`: FI index tables (`BSID`, `BSIK`, …) added to S/4 compatibility views (RW-SQL-005).
- `abap-style.md`: `TABLES` allowed for selection screens in reports/module pools.
- Validation: blind run with v0.2 met the Redware checks in 12/12 scenarios vs 0/12 baseline (`tests/results-2026-10-15.md`).

## 2026-10-15 — RW-NAM-006 clarified

- CDS entity names in UpperCamelCase after the VDM prefix (`ZI_SalesOrderItem`). Team decision.

## 2026-10-15 — Distribution (phase 7)

- Repository is now a private marketplace `redware` for Claude Code (`.claude-plugin/marketplace.json`) and Codex (`.agents/plugins/marketplace.json`), with plugin `redware-abap` v0.3.0 in `plugins/redware-abap/` (manifests for both tools).
- Skill moved from `skills/` to `plugins/redware-abap/skills/` so installs carry only the skill.
- Verified locally (isolated config dirs): `claude plugin validate . --strict` ✔, Claude Code 2.1.285 install ✔ (1 skill, no other components), Codex 0.162.1 marketplace add + plugin add ✔, `npx skills add <path> --list` finds the skill ✔.
- Remote install verified after push to private `main` (isolated config, HTTPS + gh credentials): Claude Code ✔, Codex ✔.
- `docs/installation.md`: prerequisites, macOS/Windows, updates, `npx skills`, git-clone fallback, release steps.

## 2026-11-23 — Skill v0.4: Next4S CDS layers (RW-NAM-009)

- New rule RW-NAM-009: new CDS objects in `ZNEXT4S*` packages use `ZNX4SB_` (basic), `ZNX4SS_` (system), `ZNX4SI_` (intermediate), `ZNX4SC_` (consumption), `ZNX4SVH_` (value help), `ZNX4SA_` (access control, same entity name as the protected view). Team decision; Next4S product standard.
- RW-NAM-002 table and RW-NAM-006 point to the new rule; `cds.md` describes the layer stack; `SKILL.md` core rules list it.
- Plugin version 0.4.0.

## 2026-11-23 — Skill v0.4.1: Next4S CDS names in UPPER_SNAKE_CASE (RW-NAM-009)

- All new CDS names in `ZNEXT4S*` packages (every layer, including access controls) use UPPER_SNAKE_CASE: `ZNX4SC_CONFERENCE_ORDER` / `ZNX4SA_CONFERENCE_ORDER` (was `ZNX4SC_ConferenceOrder` / `ZNX4SA_ConferenceOrder`). Element names inside the views keep UpperCamelCase. Team decision.

## 2026-11-25 — Skill v0.5.0: Next4S platform namespace (RW-NAM-010)

- New rule RW-NAM-010, from the Next4S Confluence (space NX4S): every new platform object uses the `ZNX4S` namespace (`ZNX4SDE_`, `ZNX4SDO_`, `ZNX4SS0001`, `_TAB`, `ZNX4ST0001`, `ZNX4S_<DESC>`, `ZNX4SSH`, `ZNX4SOB`, `ZNX4SCL_`, `ZNX4S_<DESC>_SRV`, `ZNX4SCONFIG`, `ZNX4SRF`, `ZNX4STR`, `ZNX4SPR`, `ZNX4SMIG`, `ZNX4SMC`, `ZNX4SCLT`, `ZNX4SSF`), the platform packages (`ZNEXT4S_ERP_ADDON`, `ZNEXT4S_DICTIONARY`, `ZNEXT4S_CODE`, `ZNEXT4S_VIEW`, `ZNEXT4S_API`) and the business glossary.
- RW-NAM-009: new layer `ZNX4SP_` (only for UI5 apps, data with no business meaning such as app state); `ZNX4SC_` is the final business view for apps and ABAP; `ZNX4SS_` clarified as user/system settings for the apps; DCL mandatory for `C`, optional for `P`; `_CFG` suffix for customizing views. Team clarification.
- RW-NAM-002: platform row points to `ZNX4S*` (no more `ZNEXT4S*` / `ZNXT*` for new objects). RW-NAM-005: `_TAB` mandatory in platform packages.
- `SKILL.md` §1 step 3 and core rules, `cds.md` updated. Plugin version 0.5.0.

## 2026-11-26 — Skill v0.5.1: `ZNX4SP_` redefined (RW-NAM-009)

- `ZNX4SP_` is now **application-specific consumption**: almost a `ZNX4SC_`, but for one report, ALV or app screen (e.g. the batch adjustment report); it may hold business data. `ZNX4SC_` is the shared, reusable view. A `P` that gains a second consumer becomes a `C`. Was: "only for UI5 apps, data with no business meaning (app state)", which was a misunderstanding.
- App state moves to `ZNX4SS_` (system), next to user and system settings.
- `SKILL.md` core rules, `naming.md` (layer table, examples, layer choice), `cds.md`, `decisions.md` updated. Team correction. Plugin version 0.5.1.

## 2026-11-26 — Skill v0.5.2: `B` optional under `_CFG` views (RW-NAM-009)

- Views over customizing tables (`_CFG`) may read the table directly, with no `ZNX4SB_` underneath (`ZNX4SC_PLANT_CFG` over `ZNX4ST0001`). A `ZNX4SB_..._CFG` is created only when needed: another CDS must read or associate the table (a `C`/`P` is never consumed by another CDS), or a technical filter would repeat. Avoids mirroring every customizing table as `B` + `C`.
- `naming.md` (layer table, rules), `cds.md`, `SKILL.md` core rules, `decisions.md` updated. Team decision. Plugin version 0.5.2.

## 2026-11-26 — Skill v0.5.3: no DCL for `_CFG` views (RW-NAM-009)

- `ZNX4SC_..._CFG` customizing views use `@AccessControl.authorizationCheck: #NOT_REQUIRED` and get no `ZNX4SA_` DCL. The DCL stays mandatory for transactional `C` views.
- `naming.md` (layer table, rules), `cds.md`, `SKILL.md` core rules, `decisions.md` updated. Team decision. Plugin version 0.5.3.

## 2026-11-26 — Skill v0.5.4: CDS label limit (RW-TXT-001)

- `@EndUserText.label` in CDS has at most 40 characters (annotation type `String(40)`); longer values are cut and activation warns. Abbreviate instead.
- `cds.md` (layout), `abap-style.md`, `SKILL.md` core rules, `decisions.md` updated. Found when activating Next4S views in `S4H/050`; team decision. Plugin version 0.5.4.

## 2026-12-14 — Plugin redware-klabin v0.1.0 + redware-abap v0.5.5

- New plugin `redware-klabin` with skill `klabin-abap-development`: Klabin S.A. workbook (Workbook ABAP/WF Klabin v5.0, Apr/2024) as an overlay on `redware-abap`.
  - `SKILL.md`: core rules, outdated workbook rules and their modern replacement, task → reference table.
  - `references/naming.md`, `references/code-standards.md`, `references/environment.md`.
  - Templates: report (local class + SALV), RF module pool (TOP/O01/I01/F01), global class.
  - Class prefixes (workbook silent) decided from a S4D sample of 13 objects by internal Klabin developers and 5 consultancies: parameters `i_/e_/c_/r_`, attributes and locals with the workbook prefixes.
- `redware-abap` v0.5.5: Klabin added to the known customers with a workbook (RW-GEN-003).
