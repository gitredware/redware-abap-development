# Classes, Messages, Errors and LUW

Read when creating or changing classes/interfaces, implementing business operations (BAPI calls, postings, updates), building messages or exceptions, or reading configuration.

## Business operations

### RW-OO-001 — Action class (Recommended)

One class per business operation, named after the action (`<prefix>CL_CREATE_PURCHASE_ORDER`, `<prefix>CL_POST_CARD_EXPENSES`):

- `constructor` receives the input and stores it;
- private steps: `setup`, `check_*`, `read_*`, `map_data`, `call_bapi`, `update_*`;
- `has_errors( )` gates the steps (stop when an `E`/`A` message exists);
- one public verb method (`create`, `handle`, `execute`) returning `bapiret2_t` (or a result structure plus messages);
- class `FINAL`, attributes private.

Loading/validating in the constructor (via `setup( )`) or starting in the public method are both accepted.
Template: [../assets/templates/action_class.abap](../assets/templates/action_class.abap).

### RW-OO-003 — `me->` (Mandatory)

Access instance attributes and methods always through `me->`.

### RW-OO-002 — Method size (Recommended)

One responsibility per method, ~50 lines as a guide. Large "handler" classes with 200-line methods should be split.

## LUW

### RW-LUW-001 — The caller owns the LUW (Recommended)

Action classes never call `COMMIT WORK`, `ROLLBACK WORK`, `BAPI_TRANSACTION_COMMIT` or `BAPI_TRANSACTION_ROLLBACK`. The orchestrator — DPC_EXT, report, job — commits or rolls back after checking the returned messages.

```abap
" caller (e.g. DPC_EXT or report)
DATA(messages) = NEW zficl_post_card_expenses( input )->execute( ).
IF line_exists( messages[ type = 'E' ] ) OR line_exists( messages[ type = 'A' ] ).
  CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
ELSE.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = abap_true.
ENDIF.
```

Reason: a commit inside a reusable class prevents composing operations in one LUW; a rollback discards the caller's pending work.

### RW-LUW-002 — No `WAIT UP TO` to wait for data (Forbidden)

Never `WAIT UP TO n SECONDS` (or a retry loop around it) to wait for data written by a previous step. Commit with wait (`BAPI_TRANSACTION_COMMIT` `wait = abap_true` / `COMMIT WORK AND WAIT`) or pass the result directly between steps. Exception only with explicit approval, documented in code.

## Configuration

### RW-CFG-001 — No hard-coded organisational values (Forbidden)

Company code, plant, purchasing organisation/group, sales area, material, tax code, document type, currency, G/L accounts, business place and similar values must not be literals or `CONSTANTS`. Read them from:

- a Z customizing table with SM30 maintenance (default); or
- `TVARVC` (STVARV) for simple parameters (a company code list, an account range).

Choose a Z table when values depend on a key (company code, plant, scenario…) or are maintained by key users; STVARV for one global value or list. When refactoring legacy code with literals, move them the same way and tell the user which entries must be maintained.

Literals/constants are acceptable for stable technical values defined by the process (e.g. `'E'` message type, a BAPI field flag).

## Messages

### RW-MSG-001 — `get_bapiret2` and the SE91 comment

- Each project has a utilities class (`<prefix>CL_UTILITIES`) with:
  ```abap
  CLASS-METHODS get_bapiret2
    IMPORTING id            TYPE symsgid
              number        TYPE symsgno
              type          TYPE symsgty
              var1          TYPE syst_msgv OPTIONAL
              var2          TYPE syst_msgv OPTIONAL
              var3          TYPE syst_msgv OPTIONAL
              var4          TYPE syst_msgv OPTIONAL
    RETURNING VALUE(return) TYPE bapiret2.
  ```
  (implemented with `BALW_BAPIRETURN_GET2`). Create it with the project prefix; never use a product's utilities class in a customer project.
- Messages are collected in a `bapiret2_t`. Literal message class and type are fine.
- **Mandatory:** wherever a message number is written, put the SE91 text as a `"` comment right after the number. No constants for message numbers.

```abap
APPEND zcomcl_utilities=>get_bapiret2( id     = 'ZCOMM'
                                       number = '010' "Empresa &1 não encontrada.
                                       type   = 'E'
                                       var1   = |{ me->entry-company_code }| ) TO me->messages.

MESSAGE s064(ab). "Não foram selecionados dados.
```

Message texts live in the message class (Portuguese), never as literals in `RAISE … message = '…'` or `i_msgv1 = '…'` (RW-TXT-001).

## Errors and exceptions

### RW-ERR-001 — `bapiret2_t` at the boundary, exceptions inside (Recommended)

- Action classes called by OData, reports or jobs return `bapiret2_t`.
- Internal, reusable methods raise a class-based exception (`ZCX_*`, T100 message) instead of filling message tables.
- The boundary class catches it and converts it with `get_bapiret2`.
- Business classes never raise Gateway exceptions (`/iwbep/cx_mgw_*`); only the DPC_EXT does.

### RW-ERR-002 — Exception classes follow SAP guidance (Recommended)

Name per environment (RW-NAM-001); exception class names must start with `ZCX_` (customer namespace rule of the class builder), e.g. `ZCX_SD_ORDER_VALIDATION`. Inherit from `CX_STATIC_CHECK` (or `CX_DYNAMIC_CHECK` / `CX_NO_CHECK` when justified), implement `IF_T100_DYN_MSG` (or `IF_T100_MESSAGE`) with texts from a message class, and pass `previous` when wrapping another exception. Never leave an empty `CATCH`.

## Testing

### RW-TST-001 — ABAP Unit only on request (Contextual)

Do not create test classes unless the user asks. When asked, follow SAP ABAP Unit practice: dependencies behind interfaces for test doubles, `FOR TESTING`, `RISK LEVEL`/`DURATION`.
