CLASS zcl_fid_auth DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_s_pakey,
        pernr TYPE persno,
        subty TYPE subty,
        objps TYPE objps,
        sprps TYPE sprps,
        endda TYPE endda,
        begda TYPE begda,
        seqnr TYPE seqnr,
      END OF ty_s_pakey.

    METHODS get_ru_unit
      IMPORTING
        iv_uname        TYPE syuname
      RETURNING VALUE(rv_unit) TYPE orgeh
      RAISING zcx_fid_auth.

    METHODS assert_ru_authorized_for_pakey
      IMPORTING
        iv_uname  TYPE syuname
        is_pakey  TYPE ty_s_pakey
      RAISING zcx_fid_auth.

  PRIVATE SECTION.
    METHODS get_user_pernr
      IMPORTING
        iv_uname        TYPE syuname
      RETURNING VALUE(rv_pernr) TYPE persno
      RAISING zcx_fid_auth.

    METHODS get_pernr_unit
      IMPORTING
        iv_pernr        TYPE persno
      RETURNING VALUE(rv_unit) TYPE orgeh
      RAISING zcx_fid_auth.

ENDCLASS.


CLASS zcl_fid_auth IMPLEMENTATION.

  METHOD get_user_pernr.
    SELECT SINGLE pernr FROM zi_fid_user_valid
      WHERE uname = @iv_uname
      INTO @rv_pernr.

    IF sy-subrc <> 0 OR rv_pernr IS INITIAL.
      RAISE EXCEPTION TYPE zcx_fid_auth
        EXPORTING
          textid = zcx_fid_auth=>no_pernr
          uname  = iv_uname.
    ENDIF.
  ENDMETHOD.

  METHOD get_pernr_unit.
    SELECT SINGLE unite FROM zi_fid_affectation
      WHERE pernr = @iv_pernr
      INTO @rv_unit.

    IF sy-subrc <> 0 OR rv_unit IS INITIAL.
      RAISE EXCEPTION TYPE zcx_fid_auth
        EXPORTING
          textid = zcx_fid_auth=>no_unit
          pernr  = iv_pernr.
    ENDIF.
  ENDMETHOD.

  METHOD get_ru_unit.
    DATA(lv_pernr) = get_user_pernr( iv_uname ).
    rv_unit = get_pernr_unit( lv_pernr ).
  ENDMETHOD.

  METHOD assert_ru_authorized_for_pakey.
    DATA(lv_ru_unit) = get_ru_unit( iv_uname ).
    DATA(lv_pernr_unit) = get_pernr_unit( is_pakey-pernr ).

    IF lv_ru_unit <> lv_pernr_unit.
      RAISE EXCEPTION TYPE zcx_fid_auth
        EXPORTING textid = zcx_fid_auth=>not_authorized.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
