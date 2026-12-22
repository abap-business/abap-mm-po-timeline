CLASS ltcl_logic DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS promises FOR TESTING.
    METHODS movements FOR TESTING.
ENDCLASS.

CLASS ltcl_logic IMPLEMENTATION.
  METHOD promises.
    DATA events TYPE zcl_bus_mm_po_timeline=>ty_events.
    DATA row TYPE zcl_bus_mm_po_timeline=>ty_event.
    DATA r TYPE zcl_bus_mm_po_timeline=>ty_result.
    row-kind = 'CONFIRM'.
    row-recorded = '20250202'.
    row-promised = '20250301'.
    row-evidence = 'Supplier mail'.
    APPEND row TO events.
    row-recorded = '20250201'.
    row-promised = '20250220'.
    APPEND row TO events.
    r = zcl_bus_mm_po_timeline=>evaluate( ordered = 9 events = events ).
    cl_abap_unit_assert=>assert_equals( act = r-shift_days exp = 9 ).
    cl_abap_unit_assert=>assert_equals( act = r-first_promise exp = '20250220' ).
  ENDMETHOD.
  METHOD movements.
    DATA events TYPE zcl_bus_mm_po_timeline=>ty_events.
    DATA row TYPE zcl_bus_mm_po_timeline=>ty_event.
    DATA r TYPE zcl_bus_mm_po_timeline=>ty_result.
    row-recorded = '20250301'.
    row-evidence = 'Doc 1'.
    row-quantity = 11.
    row-kind = 'RECEIPT'.
    APPEND row TO events.
    r = zcl_bus_mm_po_timeline=>evaluate( ordered = 10 events = events ).
    cl_abap_unit_assert=>assert_equals( act = r-excess exp = 1 ).
    cl_abap_unit_assert=>assert_initial( r-first_promise ).
    row-kind = 'REVERSAL'.
    row-quantity = 4.
    APPEND row TO events.
    r = zcl_bus_mm_po_timeline=>evaluate( ordered = 10 events = events ).
    cl_abap_unit_assert=>assert_equals( act = r-open_qty exp = 3 ).
    row-quantity = 9.
    APPEND row TO events.
    r = zcl_bus_mm_po_timeline=>evaluate( ordered = 10 events = events ).
    cl_abap_unit_assert=>assert_not_initial( r-error ).
    cl_abap_unit_assert=>assert_initial( r-events ).
  ENDMETHOD.
ENDCLASS.
