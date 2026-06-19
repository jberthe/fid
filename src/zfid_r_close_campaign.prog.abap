REPORT zfid_r_close_campaign.

START-OF-SELECTION.
  DATA(lo_campaign) = NEW zcl_fid_campaign( ).
  DATA(lo_log)       = NEW zcl_fid_bal_log( ).

  lo_log->create_log( iv_subobject = zcl_fid_bal_log=>subobject-batch ).
  lo_log->add_info( |Fermeture automatique de campagne lancee par { sy-uname }| ).

  DATA(lv_count) = lo_campaign->close_expired_campaigns( sy-uname ).

  lo_log->add_info( |{ lv_count } campagne(s) fermee(s)| ).
  lo_log->save_log( ).
