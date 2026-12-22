# abap-mm-po-timeline

Compare requested and confirmed delivery dates with goods receipts.

**[Try the Purchase Order Timeline in your browser](https://abap-business.github.io/app-mm-po-timeline/)** with editable sample data.
The [abap2UI5 app](https://github.com/abap-business/app-mm-po-timeline) runs separately from the library.

## Use in ABAP

Install this repository with abapGit. The core in `src/` has no application dependencies.
See the [executable examples](src/zcl_bus_mm_po_timeline.clas.testclasses.abap) for input types and assertions.
Always check `result-error` before consuming a result.

Evaluate one PO item with one schedule line and one unit per call.
Events are sorted by recording date with input order breaking ties.
Use a full sequence of confirmations with source references. The first
observed promise may differ from the original promise if records are missing.
Receipts and reversals take positive quantities. The first observed supplier
date and the most recent date determine the shift in calendar days.

```abap
DATA(result) = zcl_bus_mm_po_timeline=>evaluate(
  ordered = 100 events = VALUE #(
    ( recorded = '20260302' kind = 'CONFIRM' promised = '20260310' evidence = 'Mail 1' )
    ( recorded = '20260311' kind = 'RECEIPT' quantity = 60 evidence = 'GR 1' ) ) ).
```

The result shows 40 units open. Excess receipts are reported separately.
A reversal exceeding receipts to date invalidates the history.

## Mapping SAP data

Pass one authorized schedule row and its goods movements to
`zcl_bus_mm_po_timeline_api=>from_history`. Map the item keys and ordered
quantity into `ty_schedules` and receipts into `ty_movements`. Supply positive
quantities for 101/S and 102/H in one unit, with posting dates, stable order
within a day and document references. Provide supplier confirmations separately.
An order schedule date alone cannot establish what the supplier promised.

The library accepts caller-provided data. It does not read SAP tables or perform
authorization checks. Verify the mapping on your SAP release before use.
See the [mapping test](src/zcl_bus_mm_po_timeline_api.clas.testclasses.abap).

## Checks

With Node.js 22, run `npm ci` and `npm test`. CI runs abaplint on the core
with Standard, Cloud and 7.02 settings and executes transpiled ABAP Unit tests.
These checks do not certify an SAP release.
