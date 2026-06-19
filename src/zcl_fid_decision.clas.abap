CLASS zcl_fid_decision DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS constructor.

    " Hypotheses de build retenues pour les arbitrages non tranches (spec.md S12, cf. plan.md) :
    " SUBMIT_UNIT sans decision existante -> bloque (exception no_decision_to_submit) ;
    " perimetre RU = unite organisationnelle unique ; pas de verrou ENQUEUE en V1 (controle
    " SEND_FLAG refait juste avant l'UPDATE de masse). Hypotheses reversibles, a confirmer.
    METHODS approve_forfait
      IMPORTING
        iv_uname TYPE syuname
        is_pakey TYPE zcl_fid_auth=>ty_s_pakey
      RAISING zcx_fid_campaign zcx_fid_auth zcx_fid_decision.

    METHODS reject_forfait
      IMPORTING
        iv_uname TYPE syuname
        is_pakey TYPE zcl_fid_auth=>ty_s_pakey
      RAISING zcx_fid_campaign zcx_fid_auth zcx_fid_decision.

    METHODS submit_unit
      IMPORTING
        iv_uname           TYPE syuname
      RETURNING VALUE(rv_count) TYPE i
      RAISING zcx_fid_campaign zcx_fid_auth zcx_fid_decision.

    METHODS assert_forfait_modifiable
      IMPORTING
        iv_uname         TYPE syuname
        is_pakey         TYPE zcl_fid_auth=>ty_s_pakey
        iv_campaign_year TYPE numc4
      RAISING zcx_fid_campaign zcx_fid_auth zcx_fid_decision.

    METHODS upsert_decision
      IMPORTING
        iv_uname         TYPE syuname
        is_pakey         TYPE zcl_fid_auth=>ty_s_pakey
        iv_status        TYPE zfid_decision-decision_status
        iv_campaign_year TYPE numc4.

  PRIVATE SECTION.
    DATA mo_auth     TYPE REF TO zcl_fid_auth.
    DATA mo_campaign TYPE REF TO zcl_fid_campaign.

    METHODS do_decision
      IMPORTING
        iv_uname  TYPE syuname
        is_pakey  TYPE zcl_fid_auth=>ty_s_pakey
        iv_status TYPE zfid_decision-decision_status
      RAISING zcx_fid_campaign zcx_fid_auth zcx_fid_decision.

    METHODS assert_it14_exists
      IMPORTING
        is_pakey TYPE zcl_fid_auth=>ty_s_pakey
      RAISING zcx_fid_decision.

    METHODS assert_unit_not_submitted
      IMPORTING
        is_pakey         TYPE zcl_fid_auth=>ty_s_pakey
        iv_campaign_year TYPE numc4
      RAISING zcx_fid_decision.

ENDCLASS.


CLASS zcl_fid_decision IMPLEMENTATION.

  METHOD constructor.
    mo_auth     = NEW #( ).
    mo_campaign = NEW #( ).
  ENDMETHOD.

  METHOD do_decision.
    DATA(ls_campaign) = mo_campaign->get_active_campaign( ).

    assert_forfait_modifiable(
      iv_uname         = iv_uname
      is_pakey         = is_pakey
      iv_campaign_year = ls_campaign-campaign_year ).

    assert_it14_exists( is_pakey ).

    upsert_decision(
      iv_uname         = iv_uname
      is_pakey         = is_pakey
      iv_status        = iv_status
      iv_campaign_year = ls_campaign-campaign_year ).
  ENDMETHOD.

  METHOD approve_forfait.
    do_decision( iv_uname = iv_uname is_pakey = is_pakey iv_status = 'A' ).
  ENDMETHOD.

  METHOD reject_forfait.
    do_decision( iv_uname = iv_uname is_pakey = is_pakey iv_status = 'R' ).
  ENDMETHOD.

  METHOD assert_forfait_modifiable.
    mo_campaign->assert_campaign_active( ).
    mo_auth->assert_ru_authorized_for_pakey( iv_uname = iv_uname is_pakey = is_pakey ).
    assert_unit_not_submitted( is_pakey = is_pakey iv_campaign_year = iv_campaign_year ).
  ENDMETHOD.

  METHOD assert_it14_exists.
    SELECT SINGLE @abap_true FROM zi_it14_indemnite
      WHERE pernr = @is_pakey-pernr
        AND subty = @is_pakey-subty
        AND objps = @is_pakey-objps
        AND sprps = @is_pakey-sprps
        AND endda = @is_pakey-endda
        AND begda = @is_pakey-begda
        AND seqnr = @is_pakey-seqnr
      INTO @DATA(lv_found).

    IF lv_found <> abap_true.
      RAISE EXCEPTION TYPE zcx_fid_decision
        EXPORTING textid = zcx_fid_decision=>it14_not_found.
    ENDIF.
  ENDMETHOD.

  METHOD assert_unit_not_submitted.
    SELECT SINGLE send_flag FROM zfid_decision
      WHERE campaign_year = @iv_campaign_year
        AND pernr         = @is_pakey-pernr
        AND subty         = @is_pakey-subty
        AND objps         = @is_pakey-objps
        AND sprps         = @is_pakey-sprps
        AND endda         = @is_pakey-endda
        AND begda         = @is_pakey-begda
        AND seqnr         = @is_pakey-seqnr
      INTO @DATA(lv_send_flag).

    IF sy-subrc = 0 AND lv_send_flag = 'X'.
      RAISE EXCEPTION TYPE zcx_fid_decision
        EXPORTING textid = zcx_fid_decision=>already_submitted.
    ENDIF.
  ENDMETHOD.

  METHOD upsert_decision.
    SELECT SINGLE * FROM zfid_decision
      WHERE campaign_year = @iv_campaign_year
        AND pernr         = @is_pakey-pernr
        AND subty         = @is_pakey-subty
        AND objps         = @is_pakey-objps
        AND sprps         = @is_pakey-sprps
        AND endda         = @is_pakey-endda
        AND begda         = @is_pakey-begda
        AND seqnr         = @is_pakey-seqnr
      INTO @DATA(ls_existing).

    DATA lv_timestamp TYPE timestampl.
    GET TIME STAMP FIELD lv_timestamp.

    IF sy-subrc = 0.
      ls_existing-decision_status = iv_status.
      ls_existing-changed_by      = iv_uname.
      ls_existing-changed_at      = lv_timestamp.
      UPDATE zfid_decision FROM @ls_existing.
    ELSE.
      DATA ls_new TYPE zfid_decision.
      ls_new-campaign_year   = iv_campaign_year.
      ls_new-pernr            = is_pakey-pernr.
      ls_new-subty             = is_pakey-subty.
      ls_new-objps              = is_pakey-objps.
      ls_new-sprps               = is_pakey-sprps.
      ls_new-endda                = is_pakey-endda.
      ls_new-begda                 = is_pakey-begda.
      ls_new-seqnr                  = is_pakey-seqnr.
      ls_new-decision_status         = iv_status.
      ls_new-send_flag                = ''.
      ls_new-created_by               = iv_uname.
      ls_new-created_at               = lv_timestamp.
      ls_new-changed_by               = iv_uname.
      ls_new-changed_at               = lv_timestamp.
      INSERT zfid_decision FROM ls_new.
    ENDIF.
  ENDMETHOD.

  METHOD submit_unit.
    mo_campaign->assert_campaign_active( ).
    DATA(lv_ru_unit) = mo_auth->get_ru_unit( iv_uname ).
    DATA(ls_campaign) = mo_campaign->get_active_campaign( ).

    DATA lt_decision TYPE STANDARD TABLE OF zfid_decision.

    SELECT d~*
      FROM zfid_decision AS d
      INNER JOIN zi_fid_affectation AS a ON a~pernr = d~pernr
      WHERE d~campaign_year = @ls_campaign-campaign_year
        AND a~unite         = @lv_ru_unit
      INTO CORRESPONDING FIELDS OF TABLE @lt_decision.

    IF lt_decision IS INITIAL.
      RAISE EXCEPTION TYPE zcx_fid_decision
        EXPORTING textid = zcx_fid_decision=>no_decision_to_submit.
    ENDIF.

    IF line_exists( lt_decision[ send_flag = 'X' ] ).
      RAISE EXCEPTION TYPE zcx_fid_decision
        EXPORTING textid = zcx_fid_decision=>already_submitted.
    ENDIF.

    DATA lv_timestamp TYPE timestampl.
    GET TIME STAMP FIELD lv_timestamp.

    LOOP AT lt_decision ASSIGNING FIELD-SYMBOL(<ls_decision>).
      <ls_decision>-send_flag  = 'X'.
      <ls_decision>-changed_by = iv_uname.
      <ls_decision>-changed_at = lv_timestamp.
    ENDLOOP.

    UPDATE zfid_decision FROM TABLE @lt_decision.

    rv_count = lines( lt_decision ).
  ENDMETHOD.

ENDCLASS.
