CLASS zcl_bus_mm_po_timeline DEFINITION PUBLIC FINAL CREATE PRIVATE.
  PUBLIC SECTION.
    TYPES ty_quantity TYPE p LENGTH 13 DECIMALS 3.
    TYPES: BEGIN OF ty_event,
             recorded TYPE d,
             kind TYPE string,
             promised TYPE d,
             quantity TYPE ty_quantity,
             evidence TYPE string,
           END OF ty_event,
           ty_events TYPE STANDARD TABLE OF ty_event WITH DEFAULT KEY,
           BEGIN OF ty_result,
             events TYPE ty_events,
             first_promise TYPE d,
             latest_promise TYPE d,
             shift_days TYPE i,
             received TYPE ty_quantity,
             open_qty TYPE ty_quantity,
             excess TYPE ty_quantity,
             error TYPE string,
             ordered TYPE ty_quantity,
           END OF ty_result.
    CLASS-METHODS evaluate IMPORTING ordered TYPE ty_quantity events TYPE ty_events
                          RETURNING VALUE(result) TYPE ty_result.
    CLASS-METHODS valid_date IMPORTING day TYPE d RETURNING VALUE(ok) TYPE abap_bool.
ENDCLASS.

CLASS zcl_bus_mm_po_timeline IMPLEMENTATION.
  METHOD evaluate.
    DATA row TYPE ty_event.
    DATA work TYPE ty_result.
    IF ordered <= 0.
      result-error = 'Ordered quantity must be positive.'.
      RETURN.
    ENDIF.
    work-ordered = ordered.
    work-events = events.
    SORT work-events STABLE BY recorded.
    LOOP AT work-events INTO row.
      IF valid_date( row-recorded ) = abap_false OR row-evidence IS INITIAL.
        result-error = 'Each event needs a valid recording date and a source.'.
        RETURN.
      ENDIF.
      CASE row-kind.
        WHEN 'CONFIRM'.
          IF valid_date( row-promised ) = abap_false OR row-quantity <> 0.
            result-error = 'A confirmation needs a delivery date and no quantity.'.
            RETURN.
          ENDIF.
          IF work-first_promise IS INITIAL.
            work-first_promise = row-promised.
          ENDIF.
          work-latest_promise = row-promised.
          work-shift_days = row-promised - work-first_promise.
        WHEN 'RECEIPT' OR 'REVERSAL'.
          IF row-quantity <= 0 OR row-promised IS NOT INITIAL.
            result-error = 'Use positive movement quantities without a promise date.'.
            RETURN.
          ENDIF.
          IF row-kind = 'RECEIPT'.
            work-received = work-received + row-quantity.
          ELSE.
            work-received = work-received - row-quantity.
          ENDIF.
          IF work-received < 0.
            result-error = 'Reversal exceeds recorded receipts. Check history and order.'.
            RETURN.
          ENDIF.
        WHEN OTHERS.
          result-error = 'Use CONFIRM, RECEIPT or REVERSAL.'.
          RETURN.
      ENDCASE.
    ENDLOOP.
    IF ordered >= work-received.
      work-open_qty = ordered - work-received.
    ELSE.
      work-excess = work-received - ordered.
    ENDIF.
    result = work.
  ENDMETHOD.
  METHOD valid_date.
    DATA days TYPE i.
    DATA year TYPE i.
    CHECK day CO '0123456789' AND day(4) <> '0000'.
    year = day(4).
    CASE day+4(2).
      WHEN '01' OR '03' OR '05' OR '07' OR '08' OR '10' OR '12'.
        days = 31.
      WHEN '04' OR '06' OR '09' OR '11'.
        days = 30.
      WHEN '02'.
        days = 28.
        IF year MOD 400 = 0 OR ( year MOD 4 = 0 AND year MOD 100 <> 0 ).
          days = 29.
        ENDIF.
      WHEN OTHERS.
        RETURN.
    ENDCASE.
    IF day+6(2) >= '01' AND day+6(2) <= days.
      ok = abap_true.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
