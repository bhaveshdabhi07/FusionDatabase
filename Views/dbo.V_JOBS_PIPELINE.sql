SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE View [dbo].[V_JOBS_PIPELINE]
AS
select prj.ProjectID,prj.DivID,prj.ProjectNum,prj.EntityID,ent.Company,prj.ProjectManagerID,stf.Firstname,
stf.Surname,prj.ProjectStateID,prjstat.Value as ProjectStatus,prj.ProjectNotes, 
(SELECT TOP 1 pc.EntityContactID FROM ProjContacts pc WHERE ProjectID = prj.ProjectID) as EntityContactID,prj.DateAdded,ent.Email,
ent.Switchboard as MobileNo,prj.ProjectTypeID,prj.EngineerID,
STUFF((SELECT ',' + (t2.Firstname+' '+t2.Surname + '~'+t2.StaffPicture)
FROM JobTechnician t1
join Staff t2
on t1.StaffID =t2.StaffID
where t1.ProjectID = prj.ProjectID
order by t2.Firstname,t2.Surname
FOR XML PATH ('')), 1, 1, '') as TechnicianWithImage,
INVENT.Company as InvoiceCompany,
CEM.DocID,
CEM.Descr as QuoteDescr,
prj.ProjPriority,
prj.ProjectSubTypeID,
ent.EntityTypeID,
ent.entitysubtypeid,
prj.ClientPO,
prj.MasterAssetID,
prj.Vehicle,
prj.DateStart,
prj.DateEnd,
prj.CustomerDueDate,
prj.ReleaseDate,
prj.DateManufactured,
prj.ProjectName
from Projects prj
left join Entity ent
on prj.EntityID = ent.EntityID
left join Staff stf
on prj.ProjectManagerID =stf.StaffID
left join Lookup prjstat
on prj.ProjectStateID = prjstat.LookupID
Left Join Entity INVENT
ON prj.InvoiceEntityID = INVENT.EntityID
Left Join FleetDetails FD
ON prj.Vehicle = FD.fleetID
Left Join COST_ESTIMATE_MASTER CEM
ON prj.CEDocID = CEM.DocID
where prj.isJob=1

GO