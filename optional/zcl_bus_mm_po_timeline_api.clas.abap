CLASS zcl_bus_mm_po_timeline_api DEFINITION PUBLIC FINAL CREATE PRIVATE.
  PUBLIC SECTION.
    CLASS-METHODS read
      IMPORTING
        api TYPE REF TO zabaputil_if_bus_mm_po
        po TYPE string
        item TYPE string
        confirmations TYPE zcl_bus_mm_po_timeline=>ty_events OPTIONAL
      RETURNING VALUE(result) TYPE zcl_bus_mm_po_timeline=>ty_result.
ENDCLASS.

CLASS zcl_bus_mm_po_timeline_api IMPLEMENTATION.
  METHOD read.
    " Caller supplies an authorized reader and internal SAP keys.
    TYPES ty_po TYPE c LENGTH 10.
    TYPES ty_item TYPE n LENGTH 5.
    DATA orders TYPE RANGE OF ty_po.
    DATA items TYPE RANGE OF ty_item.
    DATA events TYPE zcl_bus_mm_po_timeline=>ty_events.
    IF api IS NOT BOUND OR strlen( po ) <> 10 OR strlen( item ) <> 5
       OR item CN '0123456789' OR item = '00000'.
      result-error = 'Supply a reader, ten-character PO and five-digit item.'.
      RETURN.
    ENDIF.
    orders = VALUE #( ( sign = 'I' option = 'EQ' low = po ) ).
    items = VALUE #( ( sign = 'I' option = 'EQ' low = item ) ).
    api->read_schedule_list( EXPORTING it_ebeln = orders it_ebelp = items
                             IMPORTING et_eket = DATA(schedule) ev_is_error = DATA(failed) ).
    IF failed = abap_true OR lines( schedule ) <> 1.
      result-error = 'Expected exactly one schedule line for this item.'.
      RETURN.
    ENDIF.
    READ TABLE schedule INDEX 1 INTO DATA(line).
    IF line-ebeln <> po OR line-ebelp <> item.
      result-error = 'Unexpected schedule key.'.
      RETURN.
    ENDIF.
    LOOP AT confirmations INTO DATA(entry).
      IF entry-kind <> 'CONFIRM'.
        result-error = 'Only supplier confirmations may be supplied separately.'.
        RETURN.
      ENDIF.
      APPEND entry TO events.
    ENDLOOP.
    api->read_history_list( EXPORTING it_ebeln = orders it_ebelp = items
                            IMPORTING et_ekbe = DATA(history) ev_is_error = failed ).
    IF failed = abap_true.
      result-error = 'Could not read the order history.'.
      RETURN.
    ENDIF.
    LOOP AT history INTO DATA(movement) WHERE vgabe = '1'.
      IF movement-ebeln <> po OR movement-ebelp <> item.
        result-error = 'Unexpected history key.'.
        RETURN.
      ENDIF.
      CLEAR entry.
      IF movement-bwart = '101' AND movement-shkzg = 'S'.
        entry-kind = 'RECEIPT'.
      ELSEIF movement-bwart = '102' AND movement-shkzg = 'H'.
        entry-kind = 'REVERSAL'.
      ELSE.
        result-error = 'Only standard 101 receipts and 102 reversals are supported.'.
        RETURN.
      ENDIF.
      entry-recorded = movement-budat.
      entry-quantity = movement-menge.
      entry-evidence = |{ movement-gjahr }/{ movement-belnr }/{ movement-buzei }|.
      APPEND entry TO events.
    ENDLOOP.
    result = zcl_bus_mm_po_timeline=>evaluate( ordered = line-menge events = events ).
  ENDMETHOD.
ENDCLASS.
