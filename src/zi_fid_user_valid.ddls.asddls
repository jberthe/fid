@AbapCatalog.sqlViewName: 'ZIFIDUSRVALID'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FID - Identite utilisateur valide'
@VDM.viewType: #BASIC
define view ZI_FID_USER_VALID
  as select from pa0002 as person

  left outer join pa0105 as email on  email.pernr = person.pernr
                                   and email.subty = '0010'
                                   and email.begda <= $session.system_date
                                   and email.endda >= $session.system_date

  left outer join pa0105 as phone on  phone.pernr = person.pernr
                                   and phone.subty = '0020'
                                   and phone.begda <= $session.system_date
                                   and phone.endda >= $session.system_date

  left outer join pa0105 as sysuser on  sysuser.pernr = person.pernr
                                     and sysuser.subty = '0001'
                                     and sysuser.begda <= $session.system_date
                                     and sysuser.endda >= $session.system_date
{
      // Sous-types PA0105 0010/0020 = hypothese email/telephone a confirmer cote metier (cf. plan.md)
      // Sous-type PA0105 0001 = "Nom d'utilisateur systeme (SU01)", standard SAP HCM
  key person.pernr      as Pernr,
      person.nachn       as Nachname,
      person.vorna       as Vorname,
      person.cname       as NomComplet,
      phone.usrid_long   as Telephone,
      email.usrid_long   as Email,
      sysuser.usrid      as Uname
}
where  person.begda <= $session.system_date
  and  person.endda >= $session.system_date
