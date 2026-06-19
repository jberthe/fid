REPORT zfid_r_launch_campaign.

PARAMETERS:
  p_year  TYPE numc4 OBLIGATORY,
  p_begda TYPE dats  OBLIGATORY DEFAULT sy-datum,
  p_endda TYPE dats  OBLIGATORY.

START-OF-SELECTION.
  DATA(lo_campaign)     = NEW zcl_fid_campaign( ).
  DATA(lo_notification) = NEW zcl_fid_notification( ).
  DATA(lo_log)          = NEW zcl_fid_bal_log( ).

  lo_log->create_log( iv_subobject = zcl_fid_bal_log=>subobject-campaign ).
  lo_log->add_info( |Lancement de campagne { p_year } demande par { sy-uname }| ).

  TRY.
      lo_campaign->create_campaign(
        iv_campaign_year = p_year
        iv_begda         = p_begda
        iv_endda         = p_endda
        iv_uname         = sy-uname ).

      lo_log->add_info( |Campagne { p_year } creee avec succes| ).
      lo_log->save_log( ).

      " Notification de lancement deleguee a ZCL_FID_NOTIFICATION (spec.md S7.1) ; un echec
      " d'envoi n'annule jamais la creation de campagne deja persistee.
      lo_notification->send_campaign_launch( p_year ).

      MESSAGE 'Campagne creee avec succes.' TYPE 'S'.

    CATCH zcx_fid_campaign INTO DATA(lx_campaign).
      lo_log->add_error( lx_campaign->get_text( ) ).
      lo_log->save_log( ).
      MESSAGE lx_campaign->get_text( ) TYPE 'E'.
  ENDTRY.
