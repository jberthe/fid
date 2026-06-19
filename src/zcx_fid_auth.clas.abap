CLASS zcx_fid_auth DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_t100_message.

    CONSTANTS:
      BEGIN OF no_pernr,
        msgid TYPE symsgid VALUE 'ZFID',
        msgno TYPE symsgno VALUE '001',
        attr1 TYPE scx_attrname VALUE 'UNAME',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF no_pernr,
      BEGIN OF no_unit,
        msgid TYPE symsgid VALUE 'ZFID',
        msgno TYPE symsgno VALUE '002',
        attr1 TYPE scx_attrname VALUE 'PERNR',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF no_unit,
      BEGIN OF not_authorized,
        msgid TYPE symsgid VALUE 'ZFID',
        msgno TYPE symsgno VALUE '003',
        attr1 TYPE scx_attrname VALUE '',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF not_authorized.

    DATA uname TYPE sy-uname.
    DATA pernr TYPE persno.

    METHODS constructor
      IMPORTING
        textid   LIKE if_t100_message=>t100key OPTIONAL
        previous LIKE previous OPTIONAL
        uname    TYPE sy-uname OPTIONAL
        pernr    TYPE persno OPTIONAL.

ENDCLASS.


CLASS zcx_fid_auth IMPLEMENTATION.

  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    super->constructor( previous = previous ).
    me->uname = uname.
    me->pernr = pernr.
    IF textid IS INITIAL.
      if_t100_message~t100key = not_authorized.
    ELSE.
      if_t100_message~t100key = textid.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
