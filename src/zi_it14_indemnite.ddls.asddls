@AbapCatalog.sqlViewName: 'ZIIT14INDEMN'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FID - IT14 Indemnites (Basic)'
@VDM.viewType: #BASIC
define view ZI_IT14_INDEMNITE
  as select from pa0014
{
  key pa0014.pernr   as Pernr,
  key pa0014.subty    as Subty,
  key pa0014.objps     as Objps,
  key pa0014.sprps      as Sprps,
  key pa0014.endda       as Endda,
  key pa0014.begda        as Begda,
  key pa0014.seqnr         as Seqnr,
      pa0014.lgart          as Lgart,
      pa0014.waers           as Waers,
      @Semantics.amount.currencyCode: 'Waers'
      pa0014.betrg            as Betrg,
      pa0014.anzhl             as Anzhl,
      pa0014.zeinh              as Zeinh
}
