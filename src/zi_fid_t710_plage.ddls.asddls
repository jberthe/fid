@AbapCatalog.sqlViewName: 'ZIFIDT710PLAGE'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FID - Plage salariale T710'
@VDM.viewType: #BASIC
define view ZI_FID_T710_PLAGE
  as select from pa0008 as rem

  inner join pa0001 as affect on  affect.pernr = rem.pernr
                               and affect.begda <= $session.system_date
                               and affect.endda >= $session.system_date

  inner join t500p as etab on etab.persa = affect.werks

  left outer join t710 as plage on  plage.molga = etab.molga
                                 and plage.sltyp = rem.trfar
                                 and plage.slreg = rem.trfgb
                                 and plage.slgrp = rem.trfgr
                                 and plage.sllvl = rem.trfst
                                 and plage.begda <= $session.system_date
                                 and plage.endda >= $session.system_date
{
      // Mapping TRFAR/TRFGB/TRFGR/TRFST (PA0008) -> SLTYP/SLREG/SLGRP/SLLVL (T710) : hypothese de
      // correspondance a confirmer cote metier (cf. plan.md, point semi-bloquant plage salariale).
  key rem.pernr     as Pernr,
      rem.begda       as Begda,
      rem.endda        as Endda,
      etab.molga         as Molga,
      plage.sllvl          as Niveau,
      plage.slmin            as PlageMin,
      plage.slmax              as PlageMax,
      plage.slref                as PlageReference
}
where rem.begda <= $session.system_date
  and rem.endda >= $session.system_date
