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

## Read through the local business-api subset

The repository includes its own `zif_bus_pot_reader` and `zcl_bus_pot_memory`.
No other API repository, credentials or private downloads are needed.
The [executable reader test](src/zcl_bus_mm_po_timeline_api.clas.testclasses.abap)
uses the in-memory implementation and sample records.

The selected `read_schedule_list` and `read_history_list` methods fetch one
order item. EKET provides the ordered quantity. EKBE category 1 provides
101/S receipts and 102/H reversals. Provide positive quantities in a single
unit. Split schedules and unsupported movements produce an error.
Provide supplier confirmations separately. A current schedule date is
never interpreted as a supplier promise.

```abap
DATA(result) = zcl_bus_mm_po_timeline_api=>read(
  reader = reader po = '4500001000' item = '00010' ).
```

`from_history` remains available for preloaded rows.

## Standard ABAP integration

The [optional reader](standard/zcl_bus_pot_standard.clas.abap) is outside the abapGit
source folder. Import the class and its XML separately on Standard ABAP 7.50+
and implement `authorized` in a local subclass using your business access
policy. Pass an instance as `reader` above. The implementation accepts
one exact key per filter and refuses access unless explicitly authorized.
The browser app uses manual sample data and never connects to this reader.
The SQL and business authorizations need verification on your SAP release.
For Cloud, supply a reader backed by released APIs for your system.

## Maintenance

[Source revision and selection](.github/business-api.json) · [MIT notice](LICENSES-THIRD-PARTY.txt)

The local contract retains the selected typed fields, relevant range filters
and error flag. The memory implementation takes caller-provided fixture rows.
Generic selection options, global fixture data and the BAPI message table
are omitted. This is a reduced interface with project-specific names.

Run `npm ci` and `npm test` with Node.js 22 for core lint (Standard, Cloud,
7.02), optional reader syntax checks and transpiled unit tests. The syntax
checks do not validate the system DDIC. Maintainers with a local upstream
checkout can run `python3 scripts/vendor.py /path/to/business-api --check`
to verify the pinned subset. To update, review the new commit, change the
manifest, run without `--check` and inspect the generated diff before testing.
