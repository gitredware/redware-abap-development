# CDS Views and RAP

Read when creating, changing or reviewing CDS views or RAP objects.

## RW-CDS-002 — Standard first, custom on SAP bases (Mandatory)

1. Search for a released standard view (`I_*`, release contract C1) that covers the need, preferring those SAP recommends. Verify it exists in the target system; never invent view names.
2. If a custom view is needed, build it on top of SAP standard views, not raw tables, whenever possible.
3. Only when no standard base exists, select from tables, following SAP VDM conventions:
   - names `ZI_` / `ZC_` / `ZR_` when the environment has no pattern (RW-NAM-006); in `ZNEXT4S*` packages the Next4S layers `ZNX4SB_` / `ZNX4SS_` / `ZNX4SI_` / `ZNX4SC_` / `ZNX4SP_` / `ZNX4SVH_` / `ZNX4SA_` (RW-NAM-009);
   - elements with English business names in UpperCamelCase, as SAP does: `matnr as Material`, `werks as Plant`, `maktx as MaterialName`;
   - source aliases with business names: `as BillingDocument`, `as Conditions`.

## Next4S layers (`ZNEXT4S*` packages, RW-NAM-009)

Build the stack bottom-up: `ZNX4SB_` (one source, associations only, no join; `where` only for fixed technical filters) → `ZNX4SI_` (joins, aggregations, preparation) → `ZNX4SC_` (final business view, highest level: associations, authorization; consumed by UI5 apps and ABAP). `ZNX4SP_` is almost a `ZNX4SC_`, but for one specific application (a report, an ALV, one app screen, e.g. the batch adjustment report), while `ZNX4SC_` is meant to be shared and reused in many places. Neither is ever consumed by another CDS. `ZNX4SS_` holds system data for the apps (user settings, system settings, app state, hostnames, theme), `ZNX4SVH_` value helps, and `ZNX4SA_<ENTITY_NAME>` is the DCL of the consumption view with the same entity name (mandatory for `C` except `_CFG` customizing views, which use `#NOT_REQUIRED`; optional for `P`; other layers get none). Views over customizing tables end in `_CFG` (`ZNX4SC_PLANT_CFG`) and may read the customizing table directly, without a `ZNX4SB_`; create the `B` only when another CDS has to read or associate that table, or the same technical filter would repeat. Do not mirror every customizing table as `B` + `C`. Platform CDS live in `ZNEXT4S_VIEW` (EWM) or `ZNEXT4S_ERP_ADDON` (S/4HANA), RW-NAM-010. All these names are UPPER_SNAKE_CASE (`ZNX4SC_CONFERENCE_ORDER`), unlike RW-NAM-006; element names inside the views stay in UpperCamelCase (RW-CDS-002).

## RW-CDS-001 — `define view entity` (Contextual: ABAP 7.55 / S/4HANA 2020 or newer)

New views use `define view entity` with SAP standard annotations. Do not create `define view` + `@AbapCatalog.sqlViewName`.
Exception: product objects (CheckSpot, Material Solution) keep classic views when maintained, because they support older releases.

## RW-CDS-003 — Cast to data elements (Recommended)

Cast calculated elements, literals and generically typed fields to a data element so the view inherits type, labels and F4:

```abap
cast( concat_with_space( Supplier.name1, Supplier.name2, 1 ) as zcomde_trade_represent_name ) as TradeRepresentativeName,
cast( '' as zcomde_nfe )                                                                        as NfeNumber,
```

Avoid casting to built-in types (`abap.dec`, `abap.char`) when a data element exists; keep built-in casts for intermediate calculations.

## Layout

```abap
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Comissões - Base de condições'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_CommissionConditionBase
  as select from I_BillingDocument as BillingDocument

    inner join   ZI_CommissionCondition as Conditions on  BillingDocument.PricingDocument = Conditions.PricingDocument
                                                      and Conditions.ConditionAmount     <> 0
{
  key BillingDocument.BillingDocument,
  key Conditions.PricingDocumentItem,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Conditions.ConditionAmount,
      Conditions.TransactionCurrency
}
```

- `@EndUserText.label` in Portuguese, at most 40 characters: the annotation is `String(40)`, longer values are cut and activation warns. Abbreviate when needed (`Config. cenário de conferência - básica`) (RW-TXT-001).
- Align join conditions on `and`, as in SQL (RW-SQL-002).
- No commented-out code.
- Organisational values in `where` follow RW-CFG-001 (customizing) unless they are fixed process definitions.
- Authorization: decide consciously. `#NOT_REQUIRED` is common in Redware views; for views exposed to end users (consumption/OData), consider `#CHECK` with an access control (DCL), as SAP recommends.

(The names in the layout example illustrate structure only — verify standard view and element names in the target system.)

## RW-RAP-001 — RAP (Contextual)

Redware has no RAP reference implementation yet. Follow SAP's official RAP guidance (business object `ZR_`, projection `ZC_`, behavior definition/implementation conventions, draft, EML), combined with Redware naming and coding rules. Confirm the release supports the features used.
