# Reports and ALV

Read when creating or changing ALV reports.

## RW-ALV-002 — Simple vs complex (Mandatory)

An ALV is **complex** when any of these applies:
- editable cells;
- more than one grid or screen;
- toolbar buttons that change data;
- business logic beyond read-and-display.

| Type | Code organisation |
|---|---|
| Simple | `FORM` routines, exactly as the template |
| Complex | Methods of a local class; a global class when reused elsewhere. Same steps as the template |

`FORM` in simple ALVs is a deliberate Redware choice, even though Clean ABAP treats it as obsolete.

## RW-ALV-001 — Redware ALV template (Mandatory)

Start from [../assets/templates/alv_report.abap](../assets/templates/alv_report.abap). A report contains:

1. **Header comment block**: project, module/component, report, description, execution mode (background/online), author and date, modifications.
2. **Selection screen**: block `b1` with the selection criteria; block `b2` with `p_layout` (layout variant) and F4 via `REUSE_ALV_VARIANT_F4` in `AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_layout`.
3. **Flow**: `START-OF-SELECTION` → `get_data` → `build`; then `CALL SCREEN 9001`, or `MESSAGE s064(ab). "Não foram selecionados dados.` when the output is empty.
4. **Output** typed by a **DDIC structure**; field catalog from `LVC_FIELDCATALOG_MERGE` on that structure, then adjustments (hotspot, `tech`, etc.).
5. **Screen 9001** with PF-STATUS `PF9001` and title `T9001`. PBO module `build_alv` creates `cl_gui_docking_container` + `cl_gui_alv_grid` only once and calls `set_table_for_first_display` (layout `cwidth_opt`/`zebra`/`sel_mode = 'A'`, sort, variant, `i_save = 'A'`); afterwards only refreshes.
6. **Events** (hotspot, double click…) in a local event class registered with `SET HANDLER`.
7. **Refresh** keeps the scroll position: `get_scroll_info_via_id` → reload → `refresh_table_display` → `set_scroll_info_via_id`.
8. **PAI**: `CASE ok_code`, clearing `ok_code` in every branch; `BACK` → `SET SCREEN 0`.

Data access inside the report follows [database.md](database.md) (modern syntax, horizontal layout). Column headings and titles in Portuguese via data elements/text elements (RW-TXT-001).
