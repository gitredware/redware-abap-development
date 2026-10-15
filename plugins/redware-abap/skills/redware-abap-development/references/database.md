# Database Access

Read when writing SELECTs, joins, FOR ALL ENTRIES, or choosing DDIC types. CDS views are in [cds.md](cds.md).

## Syntax and layout

### RW-SQL-001 — Modern Open SQL (Mandatory for new code)

Comma-separated field lists, `@` host variables, `INTO` as the last clause.

### RW-SQL-002 — SELECT layout (Mandatory)

Horizontal: `FROM` and `WHERE` on the first line; each further condition on its own line, starting with `AND`/`OR`, aligned under the first condition; `INTO` on the last line. Joins align `ON`/`AND` the same way.

```abap
SELECT SINGLE * FROM zcomt0001 WHERE company_code         = @me->entry-company_code
                                 AND year_month           = @me->entry-year_month
                                 AND trade_representative = @me->entry-trade_representative
                                INTO @DATA(header).

SELECT SUM( register_value ) FROM zcomt0002 WHERE company_code = @me->entry-company_code
                                              AND deleted      = @abap_false
                                             INTO @DATA(commission_value).

SELECT kostl, bukrs, bkzkp FROM csks
  FOR ALL ENTRIES IN @used_cards WHERE kokrs = @controlling_area
                                   AND kostl = @used_cards-cost_center
                                   AND datab <= @sy-datum
                                   AND datbi >= @sy-datum
                            INTO TABLE @DATA(valid_cost_centers).
```

Clause order with grouping, ordering and limits (`INTO` after `ORDER BY`, `UP TO`/`OFFSET` after `INTO`):

```abap
SELECT item~vbeln, item~matnr, SUM( item~netwr ) AS net_value
  FROM vbap AS item
  INNER JOIN vbak AS header ON  header~vbeln = item~vbeln
                            AND header~vkorg = @sales_organization
                          WHERE header~erdat >= @first_day
                            AND header~erdat <= @last_day
                       GROUP BY item~vbeln, item~matnr
                       ORDER BY item~vbeln
                      INTO TABLE @DATA(order_values)
                      UP TO 500 ROWS.
```

Wrong:

```abap
" AND at the end of the line
SELECT * FROM lips INTO TABLE @DATA(items) WHERE vbeln = @delivery AND
                                                 werks = @plant.
" fully vertical
SELECT *
  FROM makt
  INTO TABLE @DATA(descriptions)
  WHERE matnr = @material
    AND spras = @sy-langu.
" all conditions on one line
SELECT low FROM tvarvc WHERE name = 'X' AND type = 'S' AND sign = 'I' INTO TABLE @companies.
```

## What to select

### RW-SQL-003 — `SELECT *` versus field list (Recommended)

- `SELECT *` is fine when the target is a declared variable typed by the table (e.g. attribute `DATA sales_orders TYPE TABLE OF vbak`).
- Ad-hoc local reads: explicit field list with inline declaration (`INTO TABLE @DATA(…)`).
- Explicit field list whenever performance matters: large volumes, wide tables, reads in loops.

### RW-SQL-005 — Never `SELECT *` on S/4HANA compatibility views (Mandatory)

Tables such as `MARD`, `MCHB`, `MSKA`, `MBEW`, `MKPF`, `MSEG`, the stock fields of `MARC`, and the FI index tables `BSID`, `BSAD`, `BSIK`, `BSAK`, `BSIS`, `BSAS` are served in S/4HANA through compatibility (proxy) views computed from `MATDOC`/`ACDOCA`/`BSEG`. Use an explicit field list, or the standard CDS (e.g. `I_MaterialStock`). When unsure, check in SE11 whether the table has a proxy/replacement object.

### RW-SQL-004 — Prefer CDS over chains of SELECTs (Recommended)

When several tables must be combined, model a CDS view (standard first, see RW-CDS-002) and read it, instead of several SELECTs merged in memory.

## Performance basics (SAP practice)

- Guard `FOR ALL ENTRIES` with `IF <table> IS NOT INITIAL` and remove duplicates from the driver table first.
- No SELECT inside loops; read once into a sorted/hashed table.
- Filter in the database (`WHERE`, `UP TO n ROWS`, `OFFSET`), not after reading.
- `SELECT FROM @itab AS alias` / joins with internal tables are available from 7.52 and are preferred over FOR ALL ENTRIES when possible.

## DDIC types

### RW-TYP-001 — Prefer DDIC types (Recommended)

Prefer structures and table types created in the DDIC over local `TYPES` — they are reused by classes, OData, ALV and function modules. Local types are fine when the user asks for them or for a private detail of a single class. Name them per [naming.md](naming.md) (RW-NAM-001/005).
