@AbapCatalog.sqlViewName: 'ZIFIDPA0008REM'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FID - Donnees de remuneration'
@VDM.viewType: #BASIC
define view ZI_FID_PA0008_REM
  as select from pa0008
{
  key pa0008.pernr  as Pernr,
      pa0008.begda   as Begda,
      pa0008.endda    as Endda,
      pa0008.bet01     as SalaireBaseMensuel,
      pa0008.ansal      as SalaireAnnuelEffectif,
      pa0008.bsgrd       as TauxOccupation,
      pa0008.waers        as Devise,
      pa0008.trfar          as TarifType,
      pa0008.trfgb           as TarifZone,
      pa0008.trfgr            as TarifGroupe,
      pa0008.trfst              as TarifNiveau
}
where pa0008.begda <= $session.system_date
  and pa0008.endda >= $session.system_date
