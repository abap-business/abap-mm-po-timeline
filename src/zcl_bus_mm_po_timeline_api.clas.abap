CLASS zcl_bus_mm_po_timeline_api DEFINITION PUBLIC FINAL CREATE PRIVATE.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_schedule,
             ebeln TYPE string,
             ebelp TYPE string,
             menge TYPE zcl_bus_mm_po_timeline=>ty_quantity,
           END OF ty_schedule,
           ty_schedules TYPE STANDARD TABLE OF ty_schedule WITH DEFAULT KEY,
           BEGIN OF ty_movement,
             ebeln TYPE string,
             ebelp TYPE string,
             budat TYPE d,
             bwart TYPE string,
             shkzg TYPE c LENGTH 1,
             menge TYPE zcl_bus_mm_po_timeline=>ty_quantity,
             document TYPE string,
           END OF ty_movement,
           ty_movements TYPE STANDARD TABLE OF ty_movement WITH DEFAULT KEY.
    CLASS-METHODS from_history
      IMPORTING schedule TYPE ty_schedules history TYPE ty_movements
                confirmations TYPE zcl_bus_mm_po_timeline=>ty_events OPTIONAL
      RETURNING VALUE(result) TYPE zcl_bus_mm_po_timeline=>ty_result.
ENDCLASS.

CLASS zcl_bus_mm_po_timeline_api IMPLEMENTATION.
  METHOD from_history.
    DATA line TYPE ty_schedule.
    DATA movement TYPE ty_movement.
    DATA events TYPE zcl_bus_mm_po_timeline=>ty_events.
    DATA entry TYPE zcl_bus_mm_po_timeline=>ty_event.
    IF lines( schedule ) <> 1.
      result-error = 'One schedule line is required.'.
      RETURN.
    ENDIF.
    READ TABLE schedule INDEX 1 INTO line.
    IF line-ebeln IS INITIAL OR line-ebelp IS INITIAL.
      result-error = 'Missing order or item key.'.
      RETURN.
    ENDIF.
    LOOP AT confirmations INTO entry.
      IF entry-kind <> 'CONFIRM'.
        result-error = 'Expected only confirmations.'.
        RETURN.
      ENDIF.
      APPEND entry TO events.
    ENDLOOP.
    LOOP AT history INTO movement.
      IF movement-ebeln <> line-ebeln OR movement-ebelp <> line-ebelp.
        result-error = 'History spans multiple order items.'.
        RETURN.
      ENDIF.
      CLEAR entry.
      IF movement-bwart = '101' AND movement-shkzg = 'S'.
        entry-kind = 'RECEIPT'.
      ELSEIF movement-bwart = '102' AND movement-shkzg = 'H'.
        entry-kind = 'REVERSAL'.
      ELSE.
        result-error = 'Expected a 101 receipt or 102 reversal.'.
        RETURN.
      ENDIF.
      entry-recorded = movement-budat.
      entry-quantity = movement-menge.
      entry-evidence = movement-document.
      APPEND entry TO events.
    ENDLOOP.
    result = zcl_bus_mm_po_timeline=>evaluate( ordered = line-menge events = events ).
  ENDMETHOD.
ENDCLASS.
