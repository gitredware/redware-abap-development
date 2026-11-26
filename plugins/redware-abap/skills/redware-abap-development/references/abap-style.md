# ABAP Style

Read when writing or reviewing ABAP statements. Naming rules are in [naming.md](naming.md); SQL in [database.md](database.md).

## Constructor expressions

### RW-SYN-001 — Build structures with `VALUE #( )` (Recommended)

One component per line, `=` aligned. Conditional values inline with `COND #` / `SWITCH #`.

```abap
me->commission_item = VALUE #( company_code = me->entry-company_code
                               year_month   = me->entry-year_month
                               item         = COND #( WHEN me->entry-item IS NOT INITIAL THEN me->entry-item ELSE last_item + 1 )
                               posting_date = sy-datum ).
```

Use `VALUE #( BASE … )` to append lines, `REDUCE` for totals, `xsdbool( )` for boolean results, `CORRESPONDING #( )` for mapping, string templates for text and `ALPHA = IN/OUT` conversions — within the release limits.

## Internal tables

### RW-SYN-002 — Table expressions instead of `READ TABLE` (Recommended)

```abap
TRY.
    DATA(success_message) = bapi_messages[ type = 'S' id = '06' number = '017' ].
  CATCH cx_sy_itab_line_not_found.
    APPEND LINES OF bapi_messages TO me->messages.
ENDTRY.

IF line_exists( me->messages[ type = 'E' ] ).
  RETURN.
ENDIF.

DATA(cost_center) = VALUE #( valid_cost_centers[ kostl = card-cost_center ] OPTIONAL ).
```

Avoid `READ TABLE … WITH KEY` in new code. Use sorted/hashed tables for repeated key access.

## Control flow

### RW-SYN-003 — Guard clauses with `IF … RETURN` (Recommended)

```abap
" correct
IF me->header-purchase_requisition IS INITIAL.
  RETURN.
ENDIF.

" wrong (new code)
CHECK me->header-purchase_requisition IS NOT INITIAL.
```

Existing `CHECK` is legacy; rewrite it only when refactoring that method.

## Comments

### RW-DOC-001 — Comments only for complex rules (Recommended)

- Code explains itself through names and small methods. Do not comment what the code does.
- Comment only genuinely complex business rules, explaining *why*. Write those comments in **Portuguese**.
- Always allowed: the SE91 text next to a message number (RW-MSG-001) and the header block of reports (RW-ALV-001).
- Do not leave commented-out code or test data gated by `sy-uname` (team counter-example `ZCL_ZFI_FLUXO_CAIXA_DPC_EXT`).

## Texts

### RW-TXT-001 — User-facing texts in Portuguese (Contextual)

ALV headings, titles, selection texts, messages and data element labels are in Portuguese, stored in translatable texts (text elements, message classes, data elements) — never as literals in code. Customers that require translation are the exception. CDS `@EndUserText.label` has at most 40 characters (longer values are cut).

```abap
" wrong
RAISE EXCEPTION TYPE /iwbep/cx_mgw_busi_exception EXPORTING message = 'Informe o período'.
" correct: message class text, e.g. via get_bapiret2 / MESSAGE e001(zfi) "Informe o período.
```

## General

### RW-OO-002 — Method size (Recommended)

One responsibility per method; aim for one screen (~50 lines). Above that, suggest extracting methods; do not force it.

### RW-GEN-001 — Clean ABAP as fallback (Mandatory)

Where no Redware rule applies, follow the SAP Clean ABAP style guide, respecting the release of the target system.

### Obsolete statements

Do not write in new code: `CALL METHOD` (static form), `MOVE`, `COMPUTE`, `ADD/SUBTRACT/MULTIPLY/DIVIDE`, `DATA x(1)` length syntax, header lines, `OCCURS`, `RANGES`, `LIKE` for new types. Exceptions: `FORM` routines and `TABLES` (for `SELECT-OPTIONS … FOR`) in simple ALV reports and module pools (see [reports-alv.md](reports-alv.md), [dynpro-rf.md](dynpro-rf.md)).
