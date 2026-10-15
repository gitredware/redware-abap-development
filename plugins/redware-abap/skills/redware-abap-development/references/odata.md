# OData (SEGW, OData V2)

Read when creating or changing SEGW projects, MPC/DPC classes or Gateway services.

## RW-ODT-001 — Rename the generated classes (Mandatory)

In the SEGW generation dialog, replace the proposed `ZCL_Z<project>_MPC`, `_MPC_EXT`, `_DPC`, `_DPC_EXT` with the environment pattern (RW-NAM-001), e.g. `ZFICL_CASH_FLOW_DPC_EXT`.
If they were already generated with the default names, tell the user to delete them and regenerate before continuing.

## RW-ODT-002 — DPC_EXT structure (Recommended)

Template: [../assets/templates/dpc_ext.abap](../assets/templates/dpc_ext.abap).

1. **Thin DPC.** Read the request, call an action/query class, map the result. No business logic, no SELECT chains.
2. **Dispatch.** In `create_deep_entity` (and similar generic methods) use `CASE io_tech_request_context->get_entity_set_name( )`; `WHEN OTHERS` raises `/iwbep/cx_mgw_tech_exception` with `textid = /iwbep/cx_mgw_tech_exception=>internal_error`.
3. **Unexpected errors.** `CATCH cx_root INTO DATA(unexpected_error)` and re-raise `/iwbep/cx_mgw_tech_exception` with `previous = unexpected_error`. Never an empty `CATCH`, also not around `super->` calls.
4. **LUW.** The DPC_EXT is the caller: after the action class returns, `BAPI_TRANSACTION_COMMIT` (`wait = abap_true`) when there is no `E`/`A`, otherwise `BAPI_TRANSACTION_ROLLBACK` (RW-LUW-001).
5. **Messages.** Private `send_logs_to_front( entity_type msgs )`:
   - get the container lazily (`mo_context->get_message_container( )`);
   - sort and delete duplicate messages;
   - `add_messages_from_bapi( iv_entity_type = entity_type it_bapi_messages = messages iv_add_to_response_header = abap_true )`.
6. **Business errors.** Private `raise_business_error( )` raising `/iwbep/cx_mgw_busi_exception` with `textid = business_error_unlimited`, `message_unlimited` = the `E`/`A` texts joined by ` | `, and the message container.
7. **Entity sets.**
   - Read filters with `io_tech_request_context->get_filter( )->get_filter_select_options( )` and table expressions (no `READ TABLE`, no Hungarian names).
   - Validate mandatory filters and return a business error from the message class (no literal texts).
   - Support `$inlinecount` (`has_inlinecount( )`) and `$count` when the UI needs it.
   - Push filters and paging to the database (CDS + `UP TO`/`OFFSET`) for large sets; `/iwbep/cl_mgw_data_util=>paging` in memory only for small results.
8. **Exceptions from business classes.** Business classes never raise `/iwbep/*`; they return `bapiret2_t` or raise `ZCX_*`, and the DPC_EXT converts (RW-ERR-001).

## Entity design

- Base entity types on DDIC structures or CDS views (RW-TYP-001, RW-SQL-004); property names in English UpperCamelCase.
- Prefer one action class per operation (RW-OO-001); the DPC only routes.
