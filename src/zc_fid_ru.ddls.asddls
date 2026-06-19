@AbapCatalog.sqlViewName: 'ZCFIDRU'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FID - Consultation RU'
@VDM.viewType: #CONSUMPTION
define view ZC_FID_RU
  as select from ZI_FID_FORFAIT as forfait

  left outer join ZFID_CAMPAIGN as campaign on campaign.active_flag = 'X'

  left outer join ZFID_DECISION as decision on  decision.campaign_year = campaign.campaign_year
                                              and decision.pernr       = forfait.Pernr
                                              and decision.subty       = forfait.Subty
                                              and decision.objps       = forfait.Objps
                                              and decision.sprps       = forfait.Sprps
                                              and decision.endda       = forfait.Endda
                                              and decision.begda       = forfait.Begda
                                              and decision.seqnr       = forfait.Seqnr
{
  key forfait.Pernr                    as Pernr,
  key forfait.Subty                    as Subty,
  key forfait.Objps                    as Objps,
  key forfait.Sprps                    as Sprps,
  key forfait.Endda                    as Endda,
  key forfait.Begda                    as Begda,
  key forfait.Seqnr                    as Seqnr,

      forfait.Nachname                 as Nachname,
      forfait.Vorname                  as Vorname,
      forfait.Direction                as Direction,
      forfait.Activite                 as Activite,
      forfait.Unite                    as Unite,
      forfait.PosteType                as PosteType,
      forfait.Fonction                 as Fonction,
      forfait.Lgart                    as TypeForfait,
      forfait.Devise                   as Devise,
      @Semantics.amount.currencyCode: 'Devise'
      forfait.MontantForfait           as MontantForfait,
      forfait.Begda                    as DateDebutForfait,
      forfait.AnneesRestantesForfait   as AnneesRestantesForfait,

      campaign.campaign_year           as CampaignYear,
      case when campaign.active_flag = 'X' then 'X' else '' end as CampaignIsActive,

      case when decision.decision_status is not null then decision.decision_status else '' end as DecisionStatus,
      case when decision.send_flag = 'X' then 'X' else '' end as IsSubmitted,

      case when campaign.active_flag = 'X'
            and ( decision.send_flag is null or decision.send_flag <> 'X' )
            and ( decision.decision_status is null or decision.decision_status <> 'A' )
           then 'X' else '' end as CanApprove,

      case when campaign.active_flag = 'X'
            and ( decision.send_flag is null or decision.send_flag <> 'X' )
            and ( decision.decision_status is null or decision.decision_status <> 'R' )
           then 'X' else '' end as CanReject,

      case when campaign.active_flag = 'X'
            and ( decision.send_flag is null or decision.send_flag <> 'X' )
           then 'X' else '' end as CanSubmit
}
