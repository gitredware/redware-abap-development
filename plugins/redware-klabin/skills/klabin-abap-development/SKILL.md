---
name: klabin-abap-development
description: Klabin S.A. ABAP development standards (Workbook ABAP/WF Klabin v5.0, Apr/2024) for the Klabin S/4HANA systems S4D/S4Q. Use whenever writing, reviewing or changing ABAP or repository objects for Klabin — reports, module pools and RF/ITS Mobile transactions, classes, function modules, DDIC objects, BAdIs/enhancements, CDS/RAP, SEGW, Fiori — including EWM work in package ZEWM (project ATLAS / Simple WMS). Overrides redware-abap-development where they conflict.
---

# Klabin ABAP Development

Klabin has its own development workbook. **It prevails over the Redware skill** (RW-GEN-003).
Use `redware-abap-development` only for what this skill and the workbook do not cover
(e.g. SQL layout, LUW ownership, no `WAIT UP TO`, no hard-coded org values, guard clauses).

Answer the user in their language. Comments and user texts in Portuguese.

## 1. Before writing code

1. **System.** Klabin DEV `S4D/100`, QAS `S4Q/400`, SAP_BASIS 758 (S/4HANA 2023). Inline declarations,
   constructor expressions, `xsdbool`, `+=` and ABAP SQL with `@` are allowed.
2. **Package.** Ask, or take it from the task. EWM work goes to `ZEWM` or one of its subpackages
   (`ZEWM_PICKING`, `ZEWM_DEMAND_PROD`, …). Other modules: `Z<MM>` (`ZMM`, `ZSD`, `ZFLO`, `ZTRM`…).
   See [references/environment.md](references/environment.md).
3. **Name.** Follow [references/naming.md](references/naming.md). Before creating, query TADIR for the
   highest sequential of that pattern and use the next one (query in naming.md). Never guess a number.
4. **Request.** Description format `MM-RRR-DDD-ID-Descrição` (workbook 1.23). For project ATLAS the
   functional team gives the exact text, e.g. `EWM-SWMS-<iniciais>-ATLAS-E027-GAP010`. Never create or
   choose a request without the user.

## 2. Core rules (always)

- **Header block** "Klabin S/A" at the top of every program, include, function module and class
  that is created; **history line** added on every change. Exact layout in
  [references/code-standards.md](references/code-standards.md) §1.
- **Change markers** around every change in an existing Z object (and in SAP note corrections):
  `* <ID> – <INICIAIS> - DDMMAAAA – INICIO` … `* <ID> – <INICIAIS> - DDMMAAAA – FIM`.
  New objects do not need markers.
- **Prefixes (workbook 2.2)** — mandatory in programs, includes, FORMs and modules:
  `v_` global variable, `vl_` local variable, `t_` internal table, `wa_` structure, `r_` range,
  `o_` object reference, `c_` constant, `<fs_…>` field symbol, `ty_` type, `p_`/`s_`/`rb_`/`cb_`
  selection screen, `f_` FORM, `m_` MODULE, `d_` macro. In classes see code-standards §3.
- **English identifiers** (Redware RW-GEN-002) unless you are changing an object already written
  in Portuguese; then keep its language.
- **Messages** from a message class (`MESSAGE e017(zewm01)`), SE91 text as a `"` comment.
  **Texts** in text elements (`TEXT-001` or `'…'(001)`), never bare literals shown to the user.
- **Every Z transaction** has an `AUTHORITY-CHECK` (standard or Z auth object) and is assigned to a
  profile by the functional analyst — say so in the delivery notes.
- **Every new Z table** has a record date field typed `ADATE` (filled by the program), `MANDT` first,
  correct size category and buffering decided explicitly.
- **Enhancements/BAdIs:** logic lives in a class, include or function module, never in the
  enhancement body. **No `COMMIT WORK` inside enhancements/BAdIs.**
- **Never modify SAP standard objects.** Use enhancements; SAP notes follow the change-marker rule.
- **SELECT:** no `SELECT *` without reason, `SELECT SINGLE` only with the full key (else
  `UP TO 1 ROWS … ENDSELECT` with `ORDER BY`), check `FOR ALL ENTRIES` table is not initial, no
  SELECT in LOOP, no nested SELECT, JOIN ≤ 5 tables, check `sy-subrc` after every DB access.
- **Configuration values** in TVARVC (`Z_<MOD>_…`) or a SET (GS01/GS02), not hard-coded
  (workbook 2.4.2; `ZFLR2015` is obsolete).
- Run **SLIN and ATC/SCI** before release; deliver without errors or unjustified warnings.

## 3. Where the workbook is outdated

Workbook rules that conflict with correct modern ABAP. Apply the right-hand column and, if a reviewer
asks, cite the reason.

| Workbook | Do instead | Why |
|---|---|---|
| `DESCRIBE TABLE … LINES` to count rows | `lines( t_x )` | same cost, readable; used in current Klabin code |
| `RANGES r_x FOR …` | `DATA r_x TYPE RANGE OF …` | `RANGES` is obsolete (workbook shows both) |
| `MOVE a TO b` instead of MOVE-CORRESPONDING | `b = a` / `CORRESPONDING #( )` | `MOVE` is obsolete syntax |
| `READ TABLE … BINARY SEARCH` "always" | `SORTED`/`HASHED` table or table expression with `OPTIONAL`/`DEFAULT` | workbook 2.4.16 already allows it from 7.40 |
| `FREE`/`REFRESH` after every LOOP | `CLEAR`/`FREE` only when memory matters | `REFRESH` is obsolete |
| `CHECK` in LOOPs | `IF … CONTINUE` / `WHERE` | RW-SYN-002; `CHECK` outside loops leaves the block |

## 4. Read the reference for the task

| Task | Read |
|---|---|
| Naming any object (program, table, class, CDS, RAP, SEGW, Fiori, workflow) | [references/naming.md](references/naming.md) |
| Writing or changing code: header, markers, prefixes, layout, performance | [references/code-standards.md](references/code-standards.md) |
| Package, systems, utilities, request text, what the environment really looks like | [references/environment.md](references/environment.md) |

Templates (replace every `$PLACEHOLDER$`):

- [assets/templates/report.abap](assets/templates/report.abap) — executable program.
- [assets/templates/module_pool_rf.abap](assets/templates/module_pool_rf.abap) — RF/coletor module pool (TOP/O01/I01/F01).
- [assets/templates/class.abap](assets/templates/class.abap) — global class.

## 5. Existing code

- Klabin code is heterogeneous (many consultancies). Do not reformat what you do not change.
- In an existing object, keep its local style (header layout, prefixes, language) and put the change
  between change markers. New objects follow this skill.
- Keep public signatures of existing objects unless the user agrees and callers are adjusted.
