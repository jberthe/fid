CLASS zcl_fid_notification DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS constructor.

    METHODS send_campaign_launch
      IMPORTING
        iv_campaign_year TYPE numc4.

    METHODS send_unit_submitted
      IMPORTING
        iv_uname         TYPE syuname
        iv_unit          TYPE orgeh
        iv_campaign_year TYPE numc4.

    METHODS get_ru_recipients
      RETURNING VALUE(rt_email) TYPE bcsy_smtpa.

    " Hypothese retenue (cf. plan.md) : RH + DA de l'unite concernee. A confirmer cote metier ;
    " methode isolee pour ajustement facile une fois les destinataires reels connus.
    METHODS get_rh_da_recipients
      IMPORTING
        iv_unit TYPE orgeh
      RETURNING VALUE(rt_email) TYPE bcsy_smtpa.

  PRIVATE SECTION.
    DATA mo_log TYPE REF TO zcl_fid_bal_log.

    METHODS send_mail
      IMPORTING
        it_recipients TYPE bcsy_smtpa
        iv_subject    TYPE so_obj_des
        iv_body       TYPE string.

ENDCLASS.


CLASS zcl_fid_notification IMPLEMENTATION.

  METHOD constructor.
    mo_log = NEW #( ).
  ENDMETHOD.

  METHOD get_ru_recipients.
    SELECT DISTINCT email FROM zi_fid_user_valid
      WHERE email IS NOT NULL
      INTO TABLE @DATA(lt_email).

    rt_email = VALUE #( FOR <ls_email> IN lt_email ( CONV ad_smtpadr( <ls_email> ) ) ).
  ENDMETHOD.

  METHOD get_rh_da_recipients.
    SELECT DISTINCT u~email FROM zi_fid_user_valid AS u
      INNER JOIN zi_fid_affectation AS a ON a~pernr = u~pernr
      WHERE a~unite = @iv_unit
        AND u~email IS NOT NULL
      INTO TABLE @DATA(lt_email).

    rt_email = VALUE #( FOR <ls_email> IN lt_email ( CONV ad_smtpadr( <ls_email> ) ) ).
  ENDMETHOD.

  METHOD send_campaign_launch.
    mo_log->create_log( iv_subobject = zcl_fid_bal_log=>subobject-notification ).
    mo_log->add_info( |Notification lancement campagne { iv_campaign_year }| ).

    DATA(lt_recipients) = get_ru_recipients( ).

    send_mail(
      it_recipients = lt_recipients
      iv_subject    = 'Forfaits indemnites - Ouverture de campagne'
      iv_body       = |Une nouvelle campagne de controle des forfaits d'indemnites est ouverte | &&
                       |pour l'annee { iv_campaign_year }. Merci de traiter les forfaits de votre | &&
                       |unite. L'absence d'approbation explicite conduira a ne pas retenir le | &&
                       |forfait dans l'extraction finale.| ).

    mo_log->save_log( ).
  ENDMETHOD.

  METHOD send_unit_submitted.
    mo_log->create_log( iv_subobject = zcl_fid_bal_log=>subobject-notification ).
    mo_log->add_info( |Notification envoi final unite { iv_unit } campagne { iv_campaign_year }| ).

    DATA(lt_recipients) = get_rh_da_recipients( iv_unit ).

    send_mail(
      it_recipients = lt_recipients
      iv_subject    = 'Forfaits indemnites - Envoi final unite'
      iv_body       = |Le Responsable d'Unite { iv_uname } a transmis le traitement de l'unite | &&
                       |{ iv_unit } pour la campagne { iv_campaign_year }.| ).

    mo_log->save_log( ).
  ENDMETHOD.

  METHOD send_mail.
    TRY.
        DATA(lo_send_request) = cl_bcs=>create_persistent( ).

        DATA(lo_document) = cl_document_bcs=>create_document(
          i_type    = 'RAW'
          i_text    = VALUE soli_tab( ( line = iv_body ) )
          i_subject = iv_subject ).

        lo_send_request->set_document( lo_document ).

        LOOP AT it_recipients INTO DATA(lv_recipient).
          DATA(lo_recipient) = cl_cam_address_bcs=>create_internet_address( lv_recipient ).
          lo_send_request->add_recipient( lo_recipient ).
        ENDLOOP.

        lo_send_request->set_send_immediately( abap_true ).
        lo_send_request->send( ).
        COMMIT WORK.

      CATCH cx_bcs INTO DATA(lx_bcs).
        " Un echec d'envoi email ne doit jamais annuler une decision deja persistee (spec.md S9.3) :
        " on journalise uniquement en avertissement, sans relancer d'exception.
        mo_log->add_warning( |Echec d'envoi email : { lx_bcs->get_text( ) }| ).
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
