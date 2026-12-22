" Adapted from business-api (MIT). See LICENSES-THIRD-PARTY.txt.
INTERFACE zif_bus_pot_reader PUBLIC.
  TYPES: BEGIN OF ty_s_eket,
           ebeln TYPE c LENGTH 10,
           ebelp TYPE n LENGTH 5,
           etenr TYPE n LENGTH 4,
           eindt TYPE d,
           menge TYPE p LENGTH 13 DECIMALS 3,
         END OF ty_s_eket,
         ty_t_eket TYPE STANDARD TABLE OF ty_s_eket WITH DEFAULT KEY.
  TYPES ty_r_ebeln TYPE RANGE OF ty_s_eket-ebeln.
  TYPES ty_r_ebelp TYPE RANGE OF ty_s_eket-ebelp.

  METHODS read_schedule_list
    IMPORTING
      it_ebeln     TYPE ty_r_ebeln
      it_ebelp     TYPE ty_r_ebelp
    EXPORTING
      et_eket      TYPE ty_t_eket
      ev_is_error  TYPE abap_bool.
  TYPES: BEGIN OF ty_s_ekbe,
           ebeln    TYPE c LENGTH 10,
           ebelp    TYPE n LENGTH 5,
           vgabe    TYPE c LENGTH 1,
           gjahr    TYPE n LENGTH 4,
           belnr    TYPE c LENGTH 10,
           buzei    TYPE n LENGTH 4,
           bwart    TYPE c LENGTH 3,
           budat    TYPE d,
           menge    TYPE p LENGTH 13 DECIMALS 3,
           shkzg    TYPE c LENGTH 1,
         END OF ty_s_ekbe,
         ty_t_ekbe TYPE STANDARD TABLE OF ty_s_ekbe WITH DEFAULT KEY.
  TYPES ty_r_vgabe TYPE RANGE OF ty_s_ekbe-vgabe.

  METHODS read_history_list
    IMPORTING
      it_ebeln     TYPE ty_r_ebeln
      it_ebelp     TYPE ty_r_ebelp
      it_vgabe     TYPE ty_r_vgabe
    EXPORTING
      et_ekbe      TYPE ty_t_ekbe
      ev_is_error  TYPE abap_bool.
ENDINTERFACE.
