# Klabin — code standards

Source: Workbook ABAP/WF Klabin v5.0, chapter 2, plus what was observed in S4D (Dec/2026) where the
workbook is silent. Observation sample: reports `ZMMR0061`, `ZMMR2110`, `ZCOR2052`, `ZEWMR0002`,
`ZSDR0118`, `ZEWMI0001S4`, module pools `SAPMZEWM0001`, `SAPMZMMRF131`, classes
`ZCL_EWM_PICKING_VALID_PESO`, `ZCL_VPO_SALDO_PEDIDO`, `ZCL_PM_SUPERIOR_IMEDIATO`,
`ZCL_RE_MONITOR_VALIDATOR`, `ZCL_SERV_PEP_CONTABILIZACAO` (internal Klabin developers and 5 consultancies).

## 1. Header and history

First lines of every new program, include, function module and class (classes: put it at the top of
the class-relevant local types or as `"!` ABAP Doc before `CLASS … DEFINITION`).

```abap
*-----------------------------------------------------------------------
* Klabin S/A
*-----------------------------------------------------------------------
* Programa.: ZEWMR0014
* Módulo...: EWM
* Transação: ZEWMR0014
* Descrição: Movimentação em massa de UCs (coletor RF)
* Autor....: <Nome> / <Consultoria>
* Data.....: 14/12/2026
* User Exit: N/A
*
* [HISTÓRICO]
* ======== ========== ==================================================
* Data     Autor      ID/Descrição
* ======== ========== ==================================================
* 14/12/26 <INICIAIS> <ID> - Desenvolvimento inicial
*-----------------------------------------------------------------------
```

- `ID` = FTI, chamado, demanda or GAP id (e.g. `ATLAS-E027-GAP002`).
- Includes of a program get a short header (`*& Include MZEWM0001TOP`), not the full block.
- Every later change adds one history line **and** change markers in the code (§2).
- Copying an object counts as creating it: new header (workbook 2.4.22).
- The environment also has other header layouts (`Projeto : KLABIN …`, `Confidential property of
  Klabin`). Do not copy them; keep them when changing those objects.

## 2. Change markers (existing Z objects and SAP notes)

```abap
* ATLAS-E027-GAP002 – XX - 14122026 – INICIO
    <changed code>
* ATLAS-E027-GAP002 – XX - 14122026 – FIM
```

Commented-out old code stays inside the markers only when the reviewer needs to see it; otherwise
delete it (workbook 2.4.21, no dead code).

## 3. Prefixes

### Programs, includes, FORMs, modules (workbook 2.2 — mandatory)

| Element | Prefix | Example |
|---|---|---|
| Global variable | `v_` | `v_ok_code` |
| Local variable (FORM, MODULE, method of a local class) | `vl_` | `vl_lgnum` |
| Internal table (global or local) | `t_` | `t_handling_units` |
| Work area / structure | `wa_` | `wa_screen` |
| Range | `r_` | `r_vbeln TYPE RANGE OF vbeln_vl` |
| Object reference | `o_` | `o_alv` (observed in every sample; workbook silent) |
| Constant | `c_` | `c_movement_type` |
| Field symbol | `<fs_…>` | `<fs_item>` |
| Type | `ty_`, table type `ty_t_` | `ty_item`, `ty_t_item` |
| PARAMETERS / SELECT-OPTIONS | `p_` / `s_` | `p_werks`, `s_aufnr` |
| Radio button / checkbox | `rb_` / `cb_` | `rb_proc`, `cb_test` |
| FORM | `f_` | `f_read_handling_unit` |
| FORM parameters | `p_` USING, `c_` CHANGING | `USING p_batch CHANGING c_error` |
| MODULE | `m_` | `m_user_command_1001` |
| Macro | `d_` | avoid macros |

Inline declarations follow the same prefixes: `DATA(vl_item)`, `DATA(t_raw)`, `DATA(wa_data)`.
Fields of structures and internal tables have no prefix.

### Classes (workbook silent — Klabin practice)

| Element | Prefix | Observed |
|---|---|---|
| Importing / exporting / changing / returning parameter | `i_` / `e_` / `c_` / `r_` | all class samples |
| Attribute | `v_` / `t_` / `wa_` / `o_` | `ZMMR2110`, `ZMMR0061`, `ZCL_VPO_SALDO_PEDIDO` |
| Local variable in a method | `vl_` / `t_` / `wa_` / `o_` / `<fs_>` (same as programs) | `ZMMR0061`, `SAPMZEWM0001` |
| Constant | `c_` | all samples |

The environment also uses `lv_`/`lt_`/`ls_`/`lo_` for method locals (`ZMMR2110`,
`ZCL_EWM_PICKING_VALID_PESO`, `ZCL_PM_SUPERIOR_IMEDIATO`). In a **new** object use the workbook
prefixes above; in an **existing** object keep the style it already uses.

`RETURNING VALUE(r_<name>)` (Klabin practice) instead of Redware's `VALUE(return)`.
`me->` is optional (rare in the environment); use it when it improves readability.

## 4. Layout and comments

- One statement per line; Pretty Printer with keywords in UPPERCASE.
- Section separators in globals and events:
  ```abap
  *&---------------------------------------------------------------------*
  *& Definição de constantes
  *&---------------------------------------------------------------------*
  ```
  Sections: tabelas transparentes, tipos, constantes, variáveis, tabelas internas, work areas,
  field symbols, ranges, parâmetros de seleção; events `* Evento START-OF-SELECTION`.
- Comment before a block: blank line, then `* <texto>` starting in column 1 (workbook 2.2.15).
  Comment before every `PERFORM` (workbook 2.2.18).
- Inline `"` comments next to constants and global declarations (short description).
- FORM header (workbook 2.2.20):
  ```abap
  *&---------------------------------------------------------------------*
  *&      Form F_SELECT_DATA
  *&---------------------------------------------------------------------*
  *       Título: Seleciona os dados de entrada
  *&---------------------------------------------------------------------*
  * --> p_werks   Centro
  * <-- c_error   Erro na seleção
  *----------------------------------------------------------------------*
  FORM f_select_data USING p_werks TYPE werks_d CHANGING c_error TYPE abap_bool.
  ...
  ENDFORM.                    " F_SELECT_DATA
  ```
- Events with at most ~20 lines; the logic goes into FORMs or a local class.
- `CASE` with `WHEN OTHERS` when there are more than ~5 branches.
- Every `TABLES` statement only for selection-screen references.

## 5. Selection screen

- Fields referenced to DDIC (F1/F4 work). Mandatory when they are key/index fields.
- No `DEFAULT` with business values: use variants or TVARVC.
- Validate in `AT SELECTION-SCREEN [ON field]` with type E messages.
- File names: `TYPE string` or `rlgrap-filename`, lower case.

## 6. Database access (workbook 2.4.19, 2.6)

- Only the needed fields; WHERE in key/index order; `SELECT *` must be justified in a comment
  (`COUNT(*)` excepted).
- `SELECT SINGLE` only with the full key. Otherwise `SELECT … ORDER BY … UP TO 1 ROWS … ENDSELECT`
  (avoids the ATC "ambiguous SINGLE" finding — observed practice).
- No `SELECT … ENDSELECT` loops to fill tables, no SELECT in LOOP, no nested SELECT.
- `FOR ALL ENTRIES`: driver table checked `IS NOT INITIAL`, duplicates removed on the WHERE fields,
  key or indexed fields in WHERE.
- Avoid `OR` across fields on big tables (e.g. `VBFA`): several SELECTs with `APPENDING TABLE`.
- JOIN with at most 5 tables; larger → CDS view.
- No `ORDER BY` on non-indexed columns of big tables: `SORT` in memory.
- `SELECT` without WHERE only with a comment explaining why.
- Use aggregates (`SUM`, `MAX`…) in SQL instead of loops.
- Array operations for writes (`INSERT … FROM TABLE`, `MODIFY … FROM TABLE`).
- Indexes: `MANDT` first, about 3 per table at most.
- Check `sy-subrc` after every DB statement.

Layout of the statement itself: Redware RW-SQL-001/002 (ABAP SQL with `@`, `INTO` last).

## 7. Internal tables (workbook 2.4, 2.6)

- No header lines. Work areas or field symbols.
- Large tables `SORTED`, very large `HASHED`; otherwise `SORT … BY <fields>` then `BINARY SEARCH`.
  Never `BINARY SEARCH` on `HASHED`; not needed on `SORTED` with the key.
- Table expressions: `VALUE #( t_x[ … ] OPTIONAL )` or `CATCH cx_sy_itab_line_not_found`; never let
  them dump.
- Nested loops: avoid more than 3 (comment mandatory); prefer `LOOP … FROM sy-tabix` on sorted data or
  `LOOP AT … WHERE` on `SORTED`.
- `SORT` always with `BY` and the direction.
- `DELETE ADJACENT DUPLICATES … COMPARING` for duplicates.

## 8. Messages, texts, authorization

- `MESSAGE e017(zewm01). "UC atribuída a recebimento` — message class of the module, SE91 text as comment.
  RF screens: `MESSAGE … INTO wa_screen-message` and show the message screen.
- Texts in text elements (`TEXT-001`, `'Texto'(001)`); no hard-coded user-facing literals.
- `AUTHORITY-CHECK` in every Z transaction (`ZBCD0001` include exists for authorization objects).
- RFC calls: handle `system_failure` and `communication_failure` with `MESSAGE` (workbook 2.4.25).

## 9. LUW

- `COMMIT WORK` / `BAPI_TRANSACTION_COMMIT` only in the program that owns the LUW (report, RF
  module pool, job). Never in enhancements/BAdIs (workbook 2.4.14); action classes do not commit
  (Redware RW-LUW-001).
- After a failing BAPI: `BAPI_TRANSACTION_ROLLBACK` and show the BAPI messages.
- Dialog programs: prefer update task (workbook 2.4.15).
- Never `WAIT UP TO` to wait for data (Redware RW-LUW-002).

## 10. Before release

- SLIN (extended check) and ATC/SCI without errors; justify remaining warnings with pragmas.
- Performance doubts: SAT (SE30) and ST05.
- Request text, transport window and technical validation follow the Klabin flow (SoftExpert);
  the functional analyst handles profile/role assignment.
