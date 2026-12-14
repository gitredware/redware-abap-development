# Klabin — environment

Observed in S4D/100 on 14/12/2026. Re-check in the system before relying on it.

## Systems

| System | Role | SAP_BASIS | sap-janus id |
|---|---|---|---|
| S4D/100 | development | 758 | `klabin-s4d-100` |
| S4Q/400 | quality (read only) | 758 | `klabin-s4q-400` |

## Packages

- `ZEWM` — EWM. Subpackages: `ZEWM_PICKING`, `ZEWM_PICKING_NOVO`, `ZEWM_PICKING_TRANSF`,
  `ZEWM_DEMAND_PROD`, `ZEWM_ENTREG_MAOS`, `ZEWM_ENTREG_MAOS_REL`, `ZEWM_POSVAZ`, `ZEWM_CONS_ESTQ1`,
  `ZEWM_CONS_ESTQ3`, `ZEWM_CONSUL_ESTQ2`. One subpackage per Fiori/RAP app.
- `ZFLO` — Florestal (KMAD/KFAT). `ZTRM` — Treasury. Other modules: `Z<MM>` (`ZMM`, `ZSD`…).
- Never `$TMP` for anything that will be transported.

## Requests

Workbook format `MM-RRR-DDD-ID-Descrição` (module, consultancy, developer initials, ID, text).
Observed in Dec/2026:

- Project ATLAS (EWM / Simple WMS): `EWM-SWMS-<INICIAIS>-ATLAS-E027-GAP010`, `…-ATLAS-E027-TDC`.
  The request is created under the SAP project given by the functional team (e.g. `S4D_P00035`).
- Others: `STP-DUA-FNG-INC…`, `RTR-KLB-IES-PROJ…`, `RITM… - …`.

## Utilities

| Object | Use |
|---|---|
| `ZCL_UTILIDADES` (package `ZMM`) | generic helper routines — check before writing a new helper |
| `ZBCD0001` | include for authorization objects |
| SETs GS01/GS02/GS03 | predefined values per business key (e.g. plants) — read via `SETLEAF` |
| TVARVC (STVARV) | parameters, name `Z_<MM>_<WWWW>` (e.g. `Z_EWM_VLMOVE_HU_EWM`) |
| `ZFLR2015` | obsolete parameter transaction — do not use for new developments |

## Message classes (EWM)

`ZEWM01` (Mensagens EWM, used by the RF coletor GAP001), `ZEWM02_S4`, `ZEWM03_S4`.

## Reference objects

Objects that matched the workbook in the Dec/2026 sample. Use them to confirm a pattern, not as a
source of truth: the workbook and this skill decide (check their current state first).

- Report with local class and SALV, workbook prefixes in methods: `ZMMR0061`.
- Report with includes `_TOP/_SCR/_CLS`: `ZMMR2110` (KLABIN-DES20).
- RF/coletor module pool of the same project: `SAPMZEWM0001` (transaction `ZEWM0002`, ATLAS GAP001) —
  keep new RF transactions of project ATLAS consistent with it.
- Global class with `i_/e_/c_/r_` signatures: `ZCL_VPO_SALDO_PEDIDO`, `ZCL_PM_SUPERIOR_IMEDIATO`.
- EWM putaway BAdI (ATLAS GAP010): `ZCL_EWM_PUTAWAY_FILT_SORT` on `/SCWM/IF_EX_CORE_PTS_FILT_SORT`.

Known deviations in these objects (do not copy): `CHECK` in PAI modules, `DESCRIBE FIELD`, generated
SEGW class names, Portuguese identifiers in some classes.
