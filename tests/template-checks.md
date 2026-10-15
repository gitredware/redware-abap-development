# Template Syntax Checks

Each template is instantiated with concrete names/types and checked with the ABAP syntax check of a real system (nothing saved: `SyntaxCheck*Source` on existing objects).

## 2026-10-15 — S4H/100 (S/4HANA 2021, SAP_BASIS 756)

| Template | Check object | Substitutions for the check | Result |
|---|---|---|---|
| `action_class.abap` | `ZCL_SKILL_TPL_ACTION` (empty test class, package `ZLZANELLA`, request `S4HK901904`) | input/config as public local types; config read from `T001`; utilities = `ZNXTCKSCL_ABAP_UTILITIES` | ✔ no messages |
| `dpc_ext.abap` | `ZCL_SKILL_TPL_DPC_EXT` (empty test class, same package/request) | superclass `ZLZCL_SAP_OBJECTS_DPC`, entity set `TestSet`, action = `ZNXTCKSCL_STOCK_MATERIAL`, query call replaced by `CLEAR et_entityset` | ✔ no messages |
| `alv_report.abap` | proposed source against existing program `ZLZ_TIME_OUT_SAVE` (not saved) | output structure as local type; select-options on `MARC`/`MARA`; field catalog on `MARC` | ✔ no messages |

Notes:
- The `sap-mcp` create tool enforces the package naming convention (refused `ZLZCL_*` because 12/18 classes in `ZLZANELLA` use `ZCL_*`) — same behaviour the skill asks for in RW-NAM-001.
- The two test classes remain in `ZLZANELLA` as inactive empty skeletons in request `S4HK901904`; delete them when no longer needed.
- Screen 9001 / PF-STATUS of the ALV template were not checked (no dynpro tooling).
