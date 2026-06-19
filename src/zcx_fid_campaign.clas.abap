CLASS zcx_fid_campaign DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_t100_message.

    CONSTANTS:
      BEGIN OF no_active_campaign,
        msgid TYPE symsgid VALUE 'ZFID',
        msgno TYPE symsgno VALUE '010',
        attr1 TYPE scx_attrname VALUE '',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF no_active_campaign,
      BEGIN OF already_active,
        msgid TYPE symsgid VALUE 'ZFID',
        msgno TYPE symsgno VALUE '011',
        attr1 TYPE scx_attrname VALUE 'CAMPAIGN_YEAR',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF already_active,
      BEGIN OF inconsistent_dates,
        msgid TYPE symsgid VALUE 'ZFID',
        msgno TYPE symsgno VALUE '012',
        attr1 TYPE scx_attrname VALUE '',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF inconsistent_dates.

    DATA campaign_year TYPE numc4.

    METHODS constructor
      IMPORTING
        textid        LIKE if_t100_message=>t100key OPTIONAL
        previous      LIKE previous OPTIONAL
        campaign_year TYPE numc4 OPTIONAL.

ENDCLASS.


CLASS zcx_fid_campaign IMPLEMENTATION.

  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    super->constructor( previous = previous ).
    me->campaign_year = campaign_year.
    IF textid IS INITIAL.
      if_t100_message~t100key = no_active_campaign.
    ELSE.
      if_t100_message~t100key = textid.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
