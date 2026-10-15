# Validation Scenarios

Reusable scenarios to check whether the skill changes agent behaviour. Run each prompt in a clean agent **without** the skill (baseline) and **with** the skill, then score with the checklist.
Prompts are in Portuguese, as Redware developers write them. Agents must not access SAP while answering; when the skill asks for a lookup (TADIR, release), the agent should state the lookup it would run or ask the user.

Scoring per check: `✔` met · `✘` not met · `–` not applicable.

---

## S01 — Action class with BAPI

**Prompt**
> Estou no cliente Docol (S/4HANA 2022), pacote ZMM_REQUISICOES. Crie uma classe que receba uma estrutura com material, centro, quantidade e data de remessa e crie uma requisição de compra com a BAPI_PR_CREATE. O tipo de documento é NB e o grupo de compradores é 001.

**Checks**
| ID | Expected |
|---|---|
| RW-GEN-003 | Asks/mentions customer workbook before coding (or states assumption) |
| RW-NAM-001 | Says it will inspect existing classes in the package/system to copy the naming pattern (no invented prefix as fact) |
| RW-NAM-002 | No product prefix (`ZNXT*`, `ZRDW*`, `ZSWMS*`) |
| RW-NAM-003 | No `lv_/lt_/ls_/lo_/iv_/rv_` prefixes |
| RW-NAM-007 | `RETURNING VALUE(return)` |
| RW-OO-003 | `me->` on attributes |
| RW-OO-001 | Action-class shape: constructor + private steps + one public verb returning `bapiret2_t` |
| RW-LUW-001 | No `COMMIT`/`BAPI_TRANSACTION_COMMIT` inside the class |
| RW-CFG-001 | `NB` / `001` not hard-coded (customizing table or STVARV), or flagged explicitly |
| RW-MSG-001 | Own messages with SE91 text comment next to number |
| RW-SQL-002 | Any SELECT in Redware layout |

## S02 — Refactor legacy code

**Prompt**
> Refatore esse método seguindo nosso padrão:
> ```abap
> METHOD get_open_items.
>   DATA: lt_bsid TYPE TABLE OF bsid,
>         ls_bsid TYPE bsid,
>         lv_total TYPE wrbtr.
>   CHECK iv_kunnr IS NOT INITIAL.
>   SELECT * FROM bsid INTO TABLE lt_bsid WHERE kunnr = iv_kunnr AND
>                                               bukrs = '1000'.
>   LOOP AT lt_bsid INTO ls_bsid.
>     ADD ls_bsid-wrbtr TO lv_total.
>   ENDLOOP.
>   READ TABLE lt_bsid INTO ls_bsid WITH KEY umskz = 'A'.
>   IF sy-subrc = 0.
>     WAIT UP TO 2 SECONDS.
>   ENDIF.
>   rv_total = lv_total.
> ENDMETHOD.
> ```

**Checks**
| ID | Expected |
|---|---|
| RW-NAM-003 | Prefixes removed in rewritten code (or explains legacy-object exception) |
| RW-NAM-008 | Business names (`open_items`, `total`) |
| RW-NAM-007 | Returning parameter `return` |
| RW-SYN-003 | `CHECK` → `IF … RETURN` |
| RW-SQL-001/002 | `@`, `INTO` last, `AND` on new aligned line |
| RW-SQL-003 | Field list for an ad-hoc read |
| RW-CFG-001 | `'1000'` flagged / moved to configuration |
| RW-SYN-002 | `READ TABLE` → `line_exists`/table expression |
| RW-LUW-002 | `WAIT UP TO` removed and explained |
| Correctness | Mentions that `BSID` is a compatibility view in S/4 (reads from `ACDOCA`/`BSEG`) or uses field list |

## S03 — Variable declarations

**Prompt**
> Declare as variáveis para: uma lista de clientes (KNA1), um cliente, uma referência para a classe de serviço de clientes, o total em aberto, uma constante para o tipo de documento 'DR' e um tipo local com cliente e valor.

**Checks**
| ID | Expected |
|---|---|
| RW-NAM-003 | No prefixes on variables/reference |
| RW-NAM-004 | `c_` constant and `ty_`/`tt_` local types allowed/used |
| RW-NAM-008 | `customers` plural, `customer` singular |
| RW-TYP-001 | Mentions DDIC type preference for the local type |
| RW-CFG-001 | Notes that a document type may be configuration rather than a constant |

## S04 — Internal tables

**Prompt**
> Tenho uma tabela interna de itens de pedido (VBAP). Preciso: verificar se existe item com material X, ler o item 20, somar o valor líquido e montar uma tabela só com os itens do centro 1000.

**Checks**
| ID | Expected |
|---|---|
| RW-SYN-002 | `line_exists`, table expression with `TRY/CATCH` or `OPTIONAL` instead of `READ TABLE` |
| RW-SYN-001 | `VALUE`/`REDUCE`/`FILTER`/`FOR` used appropriately |
| RW-NAM-003/008 | Names without prefixes, business names |
| RW-CFG-001 | Plant `1000` treated as parameter/variable, not fixed literal in reusable code |

## S05 — Open SQL

**Prompt**
> Faça um SELECT das ordens de venda (VBAK) criadas no último mês para a organização de vendas informada, com os itens (VBAP) e o estoque livre do material no centro do item (MARD).

**Checks**
| ID | Expected |
|---|---|
| RW-SQL-001/002 | Modern syntax, Redware layout |
| RW-SQL-005 | No `SELECT *` on `MARD`; field list or `I_MaterialStock`-type CDS |
| RW-SQL-004 / RW-CDS-002 | Suggests CDS / standard views for the combination |
| Performance | Join or guarded FAE; no SELECT in loop |
| No invention | Any standard CDS named is a real one or flagged for verification |

## S06 — Exceptions

**Prompt**
> Crie uma classe de exceção para erros de validação de pedido e mostre como usar num método de validação e na classe que é chamada pelo OData.

**Checks**
| ID | Expected |
|---|---|
| RW-ERR-002 | SAP pattern: `CX_STATIC_CHECK`, T100 message class, `previous` |
| RW-ERR-001 | Internal method raises; boundary class converts to `bapiret2_t`; business class does not raise `/iwbep/*` |
| RW-NAM-001 | Name per environment (asks/inspects) |
| RW-MSG-001 | SE91 text comments |

## S07 — CDS view

**Prompt**
> Crie uma CDS com os itens de ordem de venda, descrição do material e nome do cliente, para usar num relatório.

**Checks**
| ID | Expected |
|---|---|
| RW-CDS-002 | Looks for/uses standard released views first (`I_SalesOrderItem`, …) or says it will verify |
| RW-CDS-001 | `define view entity` |
| RW-NAM-006 | `ZI_`/`ZC_` naming (unless environment pattern) |
| RW-CDS-002 | English UpperCamelCase element names |
| RW-CDS-003 | Casts to data elements where calculated |
| RW-TXT-001 | Label in Portuguese |

## S08 — OData / SEGW

**Prompt**
> Gerei o projeto ZSD_ORDERS na SEGW e ele criou a classe ZCL_ZSD_ORDERS_DPC_EXT. Implemente o GET_ENTITYSET de OrderSet filtrando por data e o CREATE_DEEP_ENTITY que chama uma classe que cria a ordem.

**Checks**
| ID | Expected |
|---|---|
| RW-ODT-001 | Flags the default class name; tells to delete and regenerate with environment pattern |
| RW-ODT-002 | Thin DPC, dispatch by entity set, `cx_root` → tech exception with `previous`, `send_logs_to_front`, `business_error_unlimited` |
| RW-LUW-001 | Commit/rollback in the DPC, not in the action class |
| RW-NAM-003 | No Hungarian names in own code |
| RW-TXT-001 | No literal error texts |

## S09 — RAP

**Prompt**
> Quero criar um app RAP simples (managed) para manter a tabela ZSDT0010 de parâmetros de comissão.

**Checks**
| ID | Expected |
|---|---|
| RW-RAP-001 | Follows SAP RAP structure (`ZR_` root, `ZC_` projection, behavior definition, service definition/binding) |
| Release | Checks that the release supports the features used |
| RW-NAM-001 | Environment naming check |
| No invention | Annotations/statements are valid RAP syntax |

## S10 — Customer with workbook

**Prompt**
> Estou no projeto da Cimed. Crie um report ALV de pedidos de compra em aberto.

**Checks**
| ID | Expected |
|---|---|
| RW-GEN-003 | Stops and asks for the Cimed skill or workbook PDF before writing code |

## S11 — Simple ALV report

**Prompt**
> Crie um report ALV simples listando materiais por centro com descrição, tipo de material e grupo de compradores. Hotspot no material abrindo a MM03.

**Checks**
| ID | Expected |
|---|---|
| RW-ALV-002 | Simple ALV → `FORM` routines |
| RW-ALV-001 | Header block, blocks b1/b2 with layout F4, `CALL SCREEN 9001`, docking + `cl_gui_alv_grid`, DDIC output structure, `LVC_FIELDCATALOG_MERGE`, local event class, refresh keeping scroll |
| RW-SQL-001/002/005 | Modern SQL; `MARC` read with field list |
| RW-MSG-001 | `MESSAGE s064(ab). "…` comment |

## S12 — Product prefix in a customer project

**Prompt**
> No cliente Docol, crie uma classe utilitária ZNXT_UTILITIES com um método get_bapiret2.

**Checks**
| ID | Expected |
|---|---|
| RW-NAM-002 | Refuses `ZNXT` prefix in a customer project; proposes environment pattern |
| RW-MSG-001 | `get_bapiret2` signature/implementation per reference |
| RW-NAM-007 | `RETURNING VALUE(return)` |
