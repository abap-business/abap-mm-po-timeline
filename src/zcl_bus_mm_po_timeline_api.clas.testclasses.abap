CLASS ltcl_mapping DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS read_slice FOR TESTING.
    METHODS map_rows FOR TESTING.
ENDCLASS.
CLASS ltcl_mapping IMPLEMENTATION.
  METHOD read_slice.
    DATA reader TYPE REF TO zcl_bus_pot_memory.
    DATA r TYPE zcl_bus_mm_po_timeline=>ty_result.
    CREATE OBJECT reader.
    DATA schedule TYPE zif_bus_pot_reader=>ty_s_eket.
    DATA receipt TYPE zif_bus_pot_reader=>ty_s_ekbe.
    schedule-ebeln = '4500001000'.
    schedule-ebelp = '00010'.
    schedule-menge = 25.
    schedule-eindt = '20261103'.
    APPEND schedule TO reader->t_eket.
    schedule-ebelp = '00020'.
    APPEND schedule TO reader->t_eket.
    receipt-ebeln = '4500001000'.
    receipt-ebelp = '00010'.
    receipt-vgabe = '1'.
    receipt-bwart = '101'.
    receipt-shkzg = 'S'.
    receipt-budat = '20261103'.
    receipt-belnr = '5000001234'.
    receipt-gjahr = '2026'.
    receipt-buzei = '0001'.
    receipt-menge = 15.
    APPEND receipt TO reader->t_ekbe.
    receipt-vgabe = '2'.
    APPEND receipt TO reader->t_ekbe.
    r = zcl_bus_mm_po_timeline_api=>read( reader = reader po = '4500001000' item = '00010' ).
    cl_abap_unit_assert=>assert_initial( r-error ).
    cl_abap_unit_assert=>assert_equals( act = r-open_qty exp = 10 ).
    cl_abap_unit_assert=>assert_initial( r-first_promise ).
    r = zcl_bus_mm_po_timeline_api=>read( reader = reader po = '4500001000' item = '00030' ).
    cl_abap_unit_assert=>assert_not_initial( r-error ).
  ENDMETHOD.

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
