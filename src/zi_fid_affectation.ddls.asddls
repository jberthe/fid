@AbapCatalog.sqlViewName: 'ZIFIDAFFECT'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FID - Affectation organisationnelle'
@VDM.viewType: #BASIC
define view ZI_FID_AFFECTATION
  as select from pa0001
{
  key pa0001.pernr  as Pernr,
      pa0001.begda   as Begda,
      pa0001.endda    as Endda,
      pa0001.bukrs     as Direction,
      pa0001.werks      as Activite,
      pa0001.orgeh       as Unite,
      pa0001.plans        as PosteType,
      pa0001.stell         as Fonction
}
where pa0001.begda <= $session.system_date
  and pa0001.endda >= $session.system_date
