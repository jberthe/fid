class ZCL_ZGW_FID_MAIN_DPC_EXT definition
  public
  inheriting from ZCL_ZGW_FID_MAIN_DPC
  create public .

public section.

  methods /IWBEP/IF_MGW_APPL_SRV_RUNTIME~EXECUTE_ACTION
    redefinition .
protected section.
private section.
ENDCLASS.



CLASS ZCL_ZGW_FID_MAIN_DPC_EXT IMPLEMENTATION.

  METHOD /iwbep/if_mgw_appl_srv_runtime~execute_action.
    DATA: ls_pakey TYPE zcl_fid_auth=>ty_s_pakey,
          ls_param  TYPE zcl_zgw_fid_main_mpc=>ts_approveforfait.

    DATA(lv_action_name) = io_tech_request_context->get_function_import_name( ).

    CASE lv_action_name.

      WHEN 'ApproveForfait' OR 'RejectForfait'.
        io_tech_request_context->get_converted_parameters(
          IMPORTING es_parameter_values = ls_param ).

        ls_pakey-pernr = ls_param-pernr.
        ls_pakey-subty = ls_param-subty.
        ls_pakey-objps = ls_param-objps.
        ls_pakey-sprps = ls_param-sprps.
        CONVERT TIME STAMP ls_param-endda TIME ZONE sy-zonlo INTO DATE ls_pakey-endda.
        CONVERT TIME STAMP ls_param-begda TIME ZONE sy-zonlo INTO DATE ls_pakey-begda.
        ls_pakey-seqnr = ls_param-seqnr.

        DATA(lo_decision) = NEW zcl_fid_decision( ).

        TRY.
            IF lv_action_name = 'ApproveForfait'.
              lo_decision->approve_forfait( iv_uname = sy-uname is_pakey = ls_pakey ).
            ELSE.
              lo_decision->reject_forfait( iv_uname = sy-uname is_pakey = ls_pakey ).
            ENDIF.

          CATCH zcx_fid_auth INTO DATA(lx_auth).
            " spec.md S8.3 : ZCX_FID_AUTH -> erreur fonctionnelle d'autorisation (auth.notAllowed)
            RAISE EXCEPTION TYPE /iwbep/cx_mgw_busi_exception
              EXPORTING message_unlimited = lx_auth->get_text( ).
          CATCH zcx_fid_campaign INTO DATA(lx_campaign).
            " spec.md S8.3 : ZCX_FID_CAMPAIGN -> erreur fonctionnelle de campagne (campaign.closed)
            RAISE EXCEPTION TYPE /iwbep/cx_mgw_busi_exception
              EXPORTING message_unlimited = lx_campaign->get_text( ).
          CATCH zcx_fid_decision INTO DATA(lx_decision).
            " spec.md S8.3 : ZCX_FID_DECISION -> erreur fonctionnelle de traitement
            RAISE EXCEPTION TYPE /iwbep/cx_mgw_busi_exception
              EXPORTING message_unlimited = lx_decision->get_text( ).
        ENDTRY.

        GET REFERENCE OF abap_true INTO er_data.

      WHEN 'SubmitUnit'.
        TRY.
            NEW zcl_fid_decision( )->submit_unit( sy-uname ).

          CATCH zcx_fid_auth INTO DATA(lx_auth_su).
            RAISE EXCEPTION TYPE /iwbep/cx_mgw_busi_exception
              EXPORTING message_unlimited = lx_auth_su->get_text( ).
          CATCH zcx_fid_campaign INTO DATA(lx_campaign_su).
            RAISE EXCEPTION TYPE /iwbep/cx_mgw_busi_exception
              EXPORTING message_unlimited = lx_campaign_su->get_text( ).
          CATCH zcx_fid_decision INTO DATA(lx_decision_su).
            RAISE EXCEPTION TYPE /iwbep/cx_mgw_busi_exception
              EXPORTING message_unlimited = lx_decision_su->get_text( ).
        ENDTRY.

        " Notification finale envoyee uniquement apres succes transactionnel de l'UPDATE
        " (spec.md S7.3/S9.3) ; un echec d'envoi ne doit jamais annuler la decision persistee.
        TRY.
            NEW zcl_fid_notification( )->send_unit_submitted(
              iv_uname         = sy-uname
              iv_unit          = NEW zcl_fid_auth( )->get_ru_unit( sy-uname )
              iv_campaign_year = NEW zcl_fid_campaign( )->get_active_campaign( )-campaign_year ).
          CATCH zcx_fid_auth ##NO_HANDLER.
            " perimetre deja verifie par submit_unit ci-dessus ; echec improbable, non bloquant.
        ENDTRY.

        GET REFERENCE OF abap_true INTO er_data.

      WHEN OTHERS.
        RAISE EXCEPTION TYPE /iwbep/cx_mgw_busi_exception
          EXPORTING message_unlimited = |Action OData inconnue : { lv_action_name }|.
    ENDCASE.
  ENDMETHOD.

ENDCLASS.
