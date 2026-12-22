CLASS zcl_bus_pot_standard DEFINITION PUBLIC ABSTRACT CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_bus_pot_reader.
  PROTECTED SECTION.
    " Implement the business authorization check for the current user.
    METHODS authorized ABSTRACT
      IMPORTING po TYPE string item TYPE string
      RETURNING VALUE(allowed) TYPE abap_bool.
ENDCLASS.

CLASS zcl_bus_pot_standard IMPLEMENTATION.
  METHOD zif_bus_pot_reader~read_schedule_list.
    DATA ebeln_key LIKE LINE OF it_ebeln.
    DATA ebelp_key LIKE LINE OF it_ebelp.
    CLEAR et_eket.
    ev_is_error = abap_true.
    CHECK lines( it_ebeln ) = 1.
    READ TABLE it_ebeln INDEX 1 INTO ebeln_key.
    CHECK ebeln_key-sign = 'I' AND ebeln_key-option = 'EQ' AND ebeln_key-low IS NOT INITIAL.
    CHECK lines( it_ebelp ) = 1.
    READ TABLE it_ebelp INDEX 1 INTO ebelp_key.
    CHECK ebelp_key-sign = 'I' AND ebelp_key-option = 'EQ' AND ebelp_key-low IS NOT INITIAL.
    CHECK authorized( po = CONV string( ebeln_key-low ) item = CONV string( ebelp_key-low ) ) = abap_true.
    TRY.
        SELECT ebeln, ebelp, etenr, eindt, menge FROM eket
          WHERE ebeln = @ebeln_key-low AND ebelp = @ebelp_key-low
          INTO CORRESPONDING FIELDS OF TABLE @et_eket.
        ev_is_error = abap_false.
      CATCH cx_sy_open_sql_db.
        CLEAR et_eket.
    ENDTRY.
  ENDMETHOD.
  METHOD zif_bus_pot_reader~read_history_list.
    DATA ebeln_key LIKE LINE OF it_ebeln.
    DATA ebelp_key LIKE LINE OF it_ebelp.
    DATA vgabe_key LIKE LINE OF it_vgabe.
    CLEAR et_ekbe.
    ev_is_error = abap_true.
    CHECK lines( it_ebeln ) = 1.
    READ TABLE it_ebeln INDEX 1 INTO ebeln_key.
    CHECK ebeln_key-sign = 'I' AND ebeln_key-option = 'EQ' AND ebeln_key-low IS NOT INITIAL.
    CHECK lines( it_ebelp ) = 1.
    READ TABLE it_ebelp INDEX 1 INTO ebelp_key.
    CHECK ebelp_key-sign = 'I' AND ebelp_key-option = 'EQ' AND ebelp_key-low IS NOT INITIAL.
    CHECK lines( it_vgabe ) = 1.
    READ TABLE it_vgabe INDEX 1 INTO vgabe_key.
    CHECK vgabe_key-sign = 'I' AND vgabe_key-option = 'EQ' AND vgabe_key-low IS NOT INITIAL.
    CHECK vgabe_key-low = '1'.
    CHECK authorized( po = CONV string( ebeln_key-low ) item = CONV string( ebelp_key-low ) ) = abap_true.
    TRY.
        SELECT ebeln, ebelp, vgabe, gjahr, belnr, buzei, bwart, budat, menge, shkzg FROM ekbe
          WHERE ebeln = @ebeln_key-low AND ebelp = @ebelp_key-low AND vgabe = @vgabe_key-low
          ORDER BY budat, cpudt, cputm, gjahr, belnr, buzei
          INTO CORRESPONDING FIELDS OF TABLE @et_ekbe.
        ev_is_error = abap_false.
      CATCH cx_sy_open_sql_db.
        CLEAR et_ekbe.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
