# Changelog

All changes to rules (`docs/decisions.md`) and to the skill (`plugins/redware-abap/`) are recorded here.
Format: date — change — rule IDs — reason.

## 2026-10-15 — Initial version

- Decision register created from the team interview (Luiz) and analysis of: Redware S4H (CheckSpot, Material Solution, Simple Receipt), Summit DS4 (`Z_COMISSOES`), Bruning S4T (`ZMCP`), ALV demo report.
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
