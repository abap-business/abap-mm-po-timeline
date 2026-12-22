CLASS ltcl_mapping DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS map_rows FOR TESTING.
ENDCLASS.
CLASS ltcl_mapping IMPLEMENTATION.
  METHOD map_rows.
    DATA lines_in TYPE zcl_bus_mm_po_timeline_api=>ty_schedules.
    DATA schedule TYPE zcl_bus_mm_po_timeline_api=>ty_schedule.
    DATA history TYPE zcl_bus_mm_po_timeline_api=>ty_movements.
    DATA row TYPE zcl_bus_mm_po_timeline_api=>ty_movement.
    DATA r TYPE zcl_bus_mm_po_timeline=>ty_result.
    schedule-ebeln = '4500001000'.
    schedule-ebelp = '00010'.
    schedule-menge = 25.
    APPEND schedule TO lines_in.
    row-ebeln = schedule-ebeln.
    row-ebelp = schedule-ebelp.
    row-bwart = '101'.
    row-shkzg = 'S'.
    row-budat = '20261103'.
    row-document = 'GR 1'.
    row-menge = 15.
    APPEND row TO history.
    row-bwart = '102'.
    row-shkzg = 'H'.
    row-menge = 5.
    row-document = 'GR 2'.
    APPEND row TO history.
    r = zcl_bus_mm_po_timeline_api=>from_history( schedule = lines_in history = history ).
    cl_abap_unit_assert=>assert_equals( act = r-open_qty exp = 15 ).
    APPEND schedule TO lines_in.
    r = zcl_bus_mm_po_timeline_api=>from_history( schedule = lines_in history = history ).
    cl_abap_unit_assert=>assert_not_initial( r-error ).
  ENDMETHOD.
ENDCLASS.
