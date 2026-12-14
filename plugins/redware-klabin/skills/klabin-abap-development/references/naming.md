# Klabin — object naming

Source: Workbook ABAP/WF Klabin v5.0, chapter 1 and 7–10. "Observed" = what exists in S4D (Dec/2026).

`MM` = module code from the table below (2 or 3 characters). `9999` = next sequential number.
`WWWW` = English or Portuguese mnemonic. Prefix `Y` instead of `Z` only for objects that never leave
DEV/QAS (tests, tools).

## Module codes (workbook 1.2)

`BC` Base · `BW` · `CA` cross-application · `CO` · `CRM` · `EHS` · `EWM` · `EP` · `FI` · `FL` Florestal
(KFAT, KMAD) · `GRC` · `HR` · `IM` · `IS` · `KM` · `MM` · `PM` · `PP` · `PS` · `QM` · `SCM` · `SD` · `TM` ·
`TRM` · `WF`.

## Workbench and DDIC

| Object | Pattern | Example | Notes |
|---|---|---|---|
| Executable program | `Z<MM><T>9999`, T = `R` report, `I` interface, `C` conversion, `S` SAPscript, `D` include | `ZEWMR0013`, `ZEWMI0001S4` | Title starts with "Relatório", "Interface" or "Conversão" |
| Program include | `<PROGRAM>_TOP`, `_SCR`, `_CLS`, `_F01` | `ZMMR2110_TOP` | Observed in recent reports; workbook does not fix it |
| Module pool | `SAPMZ<MM>9999` | `SAPMZEWM0001` | |
| Module pool includes | `MZ<MM>9999TOP`, `…O<nn>` PBO, `…I<nn>` PAI, `…F<nn>` FORMs | `MZEWM0001O01` | |
| Function group | `Z<MM>G9999` | `ZEWMG0004S4` | Never add FMs to SAP groups |
| Function module | `Z<MM>F9999` or `Z<MM>F_WWWW` | `ZEWMF0007S4`, `ZFIF_IMPRIME_CHEQUE` | |
| Transaction | `Z<MM><T>9999`, T = `R`, `I`, `C`, `S`, `T` table maint. | `ZEWMT0006` | Observed: also same name as the program (`ZMMR2110`) |
| Area menu | `Z<MM>9999` | | |
| Message class | `Z<MM>` or `Z<MM>99` | `ZEWM01` | Reuse the module's class when it fits |
| Transparent table | `Z<MM>T9999` | `ZEWMT0021` | Needs `ADATE` field |
| View | `Z<MM>V9999` | | |
| Structure | `Z<MM>E9999` | `ZEWME0003` | |
| Table type | `ZTT_WWWW` | `ZTT_PICKING` | Observed also `<TABLE>_TT` |
| Line type | `ZLT_WWWW` | | |
| Type group | `ZGTXX` (5 chars) | `ZGTSD` | |
| Data element | `ZDE_WWWW` | `ZDE_MATNR` | Observed variants `ZDEEWM_…`, `ZDEWM_…`: prefer `ZDE_<MM>_WWWW` in EWM to keep the module visible |
| Domain | `ZDO_WWWW` | `ZDO_WERKS` | Observed `ZDOEWM_…` |
| Search help | `ZSH_WWWW` | `ZSH_WERKS` | |
| Lock object | `EZ<WWWW>` (≤ 16) | `EZMARA` | |
| Authorization object | `Z<MM>_WWWW` (≤ 10) | `ZMM_AUART` | |
| SAPscript / Smart Form | `Z<MM>SS9999` / `Z<MM>SF9999` | `ZHRSF0011` | |
| Package | `Z<MM>` or `Z<MM>_WWWW` subpackage | `ZEWM_PICKING` | New dev: `ZEWM`, `ZFLO` (KMAD/KFAT), `ZTRM` |
| Enhancement implementation | `Z<MM>_ENH_WWWW` | `ZBC_ENH_ORDVENDAS` | Logic in class/include/FM |
| BAdI implementation | `Z_BADI_<BADI name>` | | Observed also `ZEI_<MM>_WWWW` |
| BAdI implementing class | `ZCL_BADI_WWWW` | | Observed also `ZCL_<MM>_WWWW` |
| Class | `ZCL_WWWW` | `ZCL_LOGS` | Put the module in the mnemonic: `ZCL_EWM_…` |
| Interface | `ZIF_WWWW` | `ZIF_LOGS` | |
| Exception class | `ZCX_WWWW` | | Redware RW-ERR-002 (workbook silent) |
| Logical database | `Z<MM>9999` | | |

**`S4` suffix:** many objects end in `S4` (`ZEWMT0013S4`). They came from the ECC→S/4 migration.
New objects do **not** use it (`SAPMZEWM0001`, `ZEWME0003`, `ZEWMT0021`).

## Workflow (workbook 1.31)

Workflow `WS999000NNN` · Task `TS999000NNN` · abbreviation `Z<MM>_W_NNNN` / `Z<MM>_T_NNNN` ·
BOR object `ZBUS<std>` (sub-type) or `Z<MM>ONNNN`.

## CDS / VDM (workbook 7)

`Z<X>_<SemanticName>_<PURPOSE>_<version>`, semantic name in English UpperCamelCase, 10–30 characters,
no abbreviations, no project names. Example `ZC_MaterialMaster_QUERY`, `ZA_SalesOrderDeliveryDate`.

| Prefix | View | | Suffix | Purpose |
|---|---|---|---|---|
| `I_` | basic / composite interface | | `_QUERY` | analytical query |
| `C_` | consumption | | `_CUBE` | analytical cube |
| `R_` | restricted basic / composite | | `_DIMENSION` | analytical dimension |
| `P_` | private | | `_TXT` | language-dependent texts |
| `A_` | remote API | | `_TP` | transactional |
| `X_` | extension | | `_VH` | value help |
| `E_` | extension include | | `_BW` / `_EXTRATOR` | extractor |
| `F_` | function | | `_INB` | inbound API |
| `D_` | abstract entity | | | |

Field aliases in UpperCamelCase with semantic suffixes: `…ID`/`…UUID`, `…Is…` (boolean),
`…Amount`, `…Date`, `…Time`, `…DateTime`, `…Qty`, `…Txt`, `…Duration`.

Version suffix `_2`, `_3` only when the change breaks consumers (mandatory filter, new purpose,
restructuring). Bug fixes and optional fields do not get a new version.

## RAP (workbook 8)

- One subpackage per RAP app under the module package (e.g. `ZEWM_DEMAND_PROD` under `ZEWM`).
- Views: `ZR_<Name>_TP` root, `ZI_<Name>_TP` interface, `ZC_<Name>_TP` projection, `ZE_` extension include.
- Metadata extension: same name as the view (`_2` if more than one).
- Behavior definition: same name as the view.
- Behavior pool `ZCL_BP_WWWW` (observed also SAP's default `ZBP_R_…`), local handler `LHC_…`, local saver `LSC_…`.
- Service definition: clear name, `Z_SALES_ORDER_CONF`. Service binding: `Z_UI_<NAME>_O2` / `_O4`, `Z_API_<NAME>`.
- RAP tables: `ZT<MM>_D_WWWW` draft, `ZT<MM>_A_WWWW` active (`ZTFI_D_BANK`).

## SAP Gateway (workbook 9)

SEGW project `ZGW<MM>_WWWW` (≤ 30), e.g. `ZGWMM_CONTRATOS_HIST`, observed `ZGWEWM_PICKING_TF`.
Rename the generated classes (Redware RW-ODT-001) — the environment still has many
`ZCL_ZGWEWM_…_DPC_EXT`; do not copy that.

## Fiori (workbook 10)

Semantic object `ZS_<MM>_<App>` · technical catalog `ZCT_<MM>_<free>` · BAS project
`Z<MM>_<featureName>_<XX>`, XX = `LT` list report, `AN`/`EA` analytics, `OP` object page, `TB` table,
`OV` overview, `WL` worklist. Actions in the infinitive, CamelCase (`MudarTitular`).

## Find the next sequential number

```sql
SELECT obj_name, object, devclass FROM tadir
  WHERE pgmid = 'R3TR' AND object = 'PROG' AND obj_name LIKE 'ZEWMR%'
  ORDER BY obj_name DESCENDING
```

Change `object`/`obj_name` for the type (`TABL` + `ZEWMT%`, `FUGR` + `ZEWMG%`, `TRAN` + `ZEWM%`…).
Also check `S4`-suffixed names so the number is not reused (`ZEWMT0013S4` blocks `ZEWMT0013`).
