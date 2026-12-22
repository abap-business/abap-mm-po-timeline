" Adapted from business-api (MIT). See LICENSES-THIRD-PARTY.txt.
CLASS zcl_bus_pot_memory DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_bus_pot_reader.
    DATA t_eket TYPE zif_bus_pot_reader=>ty_t_eket.
    DATA t_ekbe TYPE zif_bus_pot_reader=>ty_t_ekbe.
ENDCLASS.

CLASS zcl_bus_pot_memory IMPLEMENTATION.
  METHOD zif_bus_pot_reader~read_schedule_list.
    DATA ls_eket TYPE zif_bus_pot_reader=>ty_s_eket.
    CLEAR: et_eket, ev_is_error.
    LOOP AT t_eket INTO ls_eket.
      IF ls_eket-ebeln NOT IN it_ebeln
          OR ls_eket-ebelp NOT IN it_ebelp.
        CONTINUE.
      ENDIF.
      INSERT ls_eket INTO TABLE et_eket.
    ENDLOOP.
  ENDMETHOD.
  METHOD zif_bus_pot_reader~read_history_list.
    DATA ls_ekbe TYPE zif_bus_pot_reader=>ty_s_ekbe.
    CLEAR: et_ekbe, ev_is_error.
    LOOP AT t_ekbe INTO ls_ekbe.
      IF ls_ekbe-ebeln NOT IN it_ebeln
          OR ls_ekbe-ebelp NOT IN it_ebelp
          OR ls_ekbe-vgabe NOT IN it_vgabe.
        CONTINUE.
      ENDIF.
      INSERT ls_ekbe INTO TABLE et_ekbe.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
