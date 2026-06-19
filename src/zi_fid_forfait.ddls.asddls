@AbapCatalog.sqlViewName: 'ZIFIDFORFAIT'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FID - Forfait enrichi (Interface)'
@VDM.viewType: #COMPOSITE
define view ZI_FID_FORFAIT
  as select from ZI_IT14_INDEMNITE as it14

  association [0..1] to ZI_FID_USER_VALID  as _User   on _User.Pernr   = it14.Pernr
  association [0..1] to ZI_FID_AFFECTATION as _Affect on _Affect.Pernr = it14.Pernr
  association [0..1] to ZI_FID_PA0008_REM  as _Rem    on _Rem.Pernr    = it14.Pernr
  association [0..1] to ZI_FID_T710_PLAGE  as _Plage  on _Plage.Pernr  = it14.Pernr
{
  key it14.Pernr   as Pernr,
  key it14.Subty    as Subty,
  key it14.Objps     as Objps,
  key it14.Sprps      as Sprps,
  key it14.Endda       as Endda,
  key it14.Begda        as Begda,
  key it14.Seqnr         as Seqnr,

      it14.Lgart         as Lgart,
      it14.Waers          as Devise,
      @Semantics.amount.currencyCode: 'Devise'
      it14.Betrg           as MontantForfait,

      _User.Nachname        as Nachname,
      _User.Vorname          as Vorname,
      _User.NomComplet        as NomComplet,
      _User.Email              as Email,
      _User.Telephone           as Telephone,

      _Affect.Direction          as Direction,
      _Affect.Activite             as Activite,
      _Affect.Unite                  as Unite,
      _Affect.PosteType                as PosteType,
      _Affect.Fonction                   as Fonction,

      @Semantics.amount.currencyCode: 'Devise'
      _Rem.SalaireBaseMensuel              as SalaireBaseMensuel,
      @Semantics.amount.currencyCode: 'Devise'
      _Rem.SalaireAnnuelEffectif             as SalaireAnnuelEffectif,
      _Rem.TauxOccupation                      as TauxOccupation,

      _Plage.Niveau                              as NiveauResponsabilite,
      @Semantics.amount.currencyCode: 'Devise'
      _Plage.PlageMin                              as PlageSalarialeMin,
      @Semantics.amount.currencyCode: 'Devise'
      _Plage.PlageMax                                as PlageSalarialeMax,

      // Montant integre au salaire mensuel = base mensuelle + forfait (hypothese a confirmer)
      @Semantics.amount.currencyCode: 'Devise'
      _Rem.SalaireBaseMensuel + it14.Betrg              as MontantIntegreSalaireMensuel,

      // Indicateur de controle de plage salariale : analyse manuelle uniquement, jamais bloquant
      case
        when _Plage.PlageMin is null then 'ND'
        when _Rem.SalaireAnnuelEffectif < _Plage.PlageMin then 'INFERIEUR'
        when _Rem.SalaireAnnuelEffectif > _Plage.PlageMax then 'SUPERIEUR'
        else 'DANS_PLAGE'
      end                                                  as IndicateurPlageSalariale,

      // Annees restantes du forfait = ENDDA - date du jour, formule provisoire (cf. plan.md)
      division( dats_days_between( cast( $session.system_date as abap.dats ), it14.Endda ), 365, 0 ) as AnneesRestantesForfait
}
