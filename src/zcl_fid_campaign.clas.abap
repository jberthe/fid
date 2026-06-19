CLASS zcl_fid_campaign DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS get_active_campaign
      RETURNING VALUE(rs_campaign) TYPE zfid_campaign.

    METHODS assert_campaign_active
      RAISING zcx_fid_campaign.

    METHODS create_campaign
      IMPORTING
        iv_campaign_year TYPE numc4
        iv_begda         TYPE dats
        iv_endda         TYPE dats
        iv_uname         TYPE syuname
      RAISING zcx_fid_campaign.

    METHODS close_expired_campaigns
      IMPORTING
        iv_uname         TYPE syuname
      RETURNING VALUE(rv_count) TYPE i.

ENDCLASS.


CLASS zcl_fid_campaign IMPLEMENTATION.

  METHOD get_active_campaign.
    SELECT SINGLE * FROM zfid_campaign
      WHERE active_flag = 'X'
      INTO CORRESPONDING FIELDS OF @rs_campaign.
  ENDMETHOD.

  METHOD assert_campaign_active.
    DATA(ls_campaign) = get_active_campaign( ).

    IF ls_campaign-campaign_year IS INITIAL.
      RAISE EXCEPTION TYPE zcx_fid_campaign
        EXPORTING textid = zcx_fid_campaign=>no_active_campaign.
    ENDIF.
  ENDMETHOD.

  METHOD create_campaign.
    IF iv_begda > iv_endda.
      RAISE EXCEPTION TYPE zcx_fid_campaign
        EXPORTING textid = zcx_fid_campaign=>inconsistent_dates.
    ENDIF.

    DATA(ls_existing) = get_active_campaign( ).
    IF ls_existing-campaign_year IS NOT INITIAL.
      RAISE EXCEPTION TYPE zcx_fid_campaign
        EXPORTING
          textid        = zcx_fid_campaign=>already_active
          campaign_year = ls_existing-campaign_year.
    ENDIF.

    DATA ls_campaign TYPE zfid_campaign.
    ls_campaign-campaign_year = iv_campaign_year.
    ls_campaign-begda         = iv_begda.
    ls_campaign-endda         = iv_endda.
    ls_campaign-active_flag   = 'X'.
    ls_campaign-created_by    = iv_uname.
    GET TIME STAMP FIELD ls_campaign-created_at.

    INSERT zfid_campaign FROM ls_campaign.
  ENDMETHOD.

  METHOD close_expired_campaigns.
    DATA lt_campaign TYPE STANDARD TABLE OF zfid_campaign.

    SELECT * FROM zfid_campaign
      WHERE active_flag = 'X'
        AND endda < @sy-datum
      INTO TABLE @lt_campaign.

    rv_count = lines( lt_campaign ).

    LOOP AT lt_campaign ASSIGNING FIELD-SYMBOL(<ls_campaign>).
      <ls_campaign>-active_flag = ''.
      <ls_campaign>-changed_by  = iv_uname.
      GET TIME STAMP FIELD <ls_campaign>-changed_at.
    ENDLOOP.

    IF lt_campaign IS NOT INITIAL.
      MODIFY zfid_campaign FROM TABLE lt_campaign.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
