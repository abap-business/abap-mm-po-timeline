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

## Optional Standard ABAP reader

The [adapter](optional/zcl_bus_mm_po_timeline_api.clas.abap) is outside the abapGit source folder.
Install [business-api](https://github.com/abap-util/business-api) and its prerequisites,
then import the optional class and XML in a separate package on Standard ABAP 7.50+.
Pass an authorized reader to `zcl_bus_mm_po_timeline_api=>read`. A live implementation is
[experimental](https://github.com/abap-util/business-api-impl). Enforce business
authorizations in your system before reading. This code has only been checked
statically against the interfaces. Test it with known records before use.
The browser demo never connects to that reader.

Use internal PO and item keys. Provide documented supplier confirmations separately. EKET supplies the quantity only. EKBE supplies 101 and 102 movements by posting date. Split schedules and other receipt types are rejected. Verify document ordering on same-day movements.

## Checks

With Node.js 22, run `npm ci` and `npm test`. CI runs abaplint on the core
with Standard, Cloud and 7.02 settings and executes transpiled ABAP Unit tests.
These checks do not certify an SAP release.
