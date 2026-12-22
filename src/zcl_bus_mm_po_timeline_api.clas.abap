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
    CLASS-METHODS read
      IMPORTING reader TYPE REF TO zif_bus_pot_reader
                po TYPE string item TYPE string
                confirmations TYPE zcl_bus_mm_po_timeline=>ty_events OPTIONAL
      RETURNING VALUE(result) TYPE zcl_bus_mm_po_timeline=>ty_result.
ENDCLASS.

CLASS zcl_bus_mm_po_timeline_api IMPLEMENTATION.
  METHOD read.
    IF reader IS NOT BOUND.
      result-error = 'Supply a reader.'.
      RETURN.
    ENDIF.
    DATA orders TYPE zif_bus_pot_reader=>ty_r_ebeln.
    DATA items TYPE zif_bus_pot_reader=>ty_r_ebelp.
    DATA kinds TYPE zif_bus_pot_reader=>ty_r_vgabe.
    DATA order_key LIKE LINE OF orders.
    DATA item_key LIKE LINE OF items.
    DATA kind LIKE LINE OF kinds.
    DATA schedules TYPE zif_bus_pot_reader=>ty_t_eket.
    DATA receipts TYPE zif_bus_pot_reader=>ty_t_ekbe.
    DATA receipt TYPE zif_bus_pot_reader=>ty_s_ekbe.
    DATA raw TYPE zif_bus_pot_reader=>ty_s_eket.
    DATA line TYPE ty_schedule.
    DATA lines_in TYPE ty_schedules.
    DATA row TYPE ty_movement.
    DATA movements TYPE ty_movements.
    DATA failed TYPE abap_bool.
    IF strlen( po ) <> 10 OR strlen( item ) <> 5 OR item CN '0123456789' OR item = '00000'.
      result-error = 'Supply internal order and item keys.'.
      RETURN.
    ENDIF.
    order_key-sign = 'I'.
    order_key-option = 'EQ'.
    order_key-low = po.
    APPEND order_key TO orders.
    item_key-sign = 'I'.
    item_key-option = 'EQ'.
    item_key-low = item.
    APPEND item_key TO items.
    kind-sign = 'I'.
    kind-option = 'EQ'.
    kind-low = '1'.
    APPEND kind TO kinds.
    reader->read_schedule_list( EXPORTING it_ebeln = orders it_ebelp = items
                                IMPORTING et_eket = schedules ev_is_error = failed ).
    IF failed = abap_true OR lines( schedules ) <> 1.
      result-error = 'Expected one readable schedule line.'.
      RETURN.
    ENDIF.
    READ TABLE schedules INDEX 1 INTO raw.
    IF raw-ebeln <> po OR raw-ebelp <> item.
      result-error = 'Unexpected schedule key.'.
      RETURN.
    ENDIF.
    MOVE-CORRESPONDING raw TO line.
    APPEND line TO lines_in.
    reader->read_history_list( EXPORTING it_ebeln = orders it_ebelp = items it_vgabe = kinds
                               IMPORTING et_ekbe = receipts ev_is_error = failed ).
    IF failed = abap_true.
      result-error = 'Cannot read the order history.'.
      RETURN.
    ENDIF.
    LOOP AT receipts INTO receipt.
      IF receipt-vgabe <> '1' OR receipt-belnr IS INITIAL.
        result-error = 'Expected a goods movement with a document number.'.
        RETURN.
      ENDIF.
      MOVE-CORRESPONDING receipt TO row.
      CONCATENATE receipt-gjahr receipt-belnr receipt-buzei INTO row-document SEPARATED BY '/'.
      APPEND row TO movements.
    ENDLOOP.
    result = from_history( schedule = lines_in history = movements confirmations = confirmations ).
  ENDMETHOD.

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
