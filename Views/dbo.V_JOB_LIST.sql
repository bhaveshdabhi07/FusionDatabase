SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE   VIEW [dbo].[V_JOB_LIST]
AS

select 
--Distinct
ISNULL(convert(int, proj.ProjectID),-999) as JobID,
proj.JobCode,
proj.ProjectName,
proj.ProjectNum as JobNo,
proj.ProjectStateID as JobStatusID,
st.Value as JobStatus,
STUFF((SELECT Distinct ', ' + CAST(s.Firstname+' '+s.Surname AS VARCHAR(max)) [text()]
         FROM JobTechnician jt
join Staff s
ON jt.StaffID = s.StaffID
         WHERE ProjectID = proj.ProjectID and jt.IsTechnician=1
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as JobTechnicians,
STUFF((SELECT Distinct ', ' + CAST(s.Firstname+' '+s.Surname + '~'+ ISNULL(s.StaffPicture,'') AS VARCHAR(max)) [text()]
         FROM JobTechnician jt
join Staff s
ON jt.StaffID = s.StaffID
         WHERE ProjectID = proj.ProjectID and jt.IsTechnician=1
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as JobTechniciansWithImages,
STUFF((SELECT Distinct ',' + CAST(jt.StaffID AS nvarchar(max)) [text()]
         FROM JobTechnician jt
         WHERE ProjectID = proj.ProjectID and jt.IsTechnician=1
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,1,'') as TechnicianIDS,
proj.EntityID,
comp.Company,
comp.accountnum as CompanyAccountNo,
comp.Email,
comp.Switchboard as MobileNo,
proj.ProjectManagerID as JobManagerID,
stf.Firstname+' '+stf.Surname as JobManager,
proj.ProjectTypeID as JobTypeID,
jt.Value as JobType,
isnull(jt.Colour,'#000000') as JobTypeColor,
proj.ProjectSubTypeID as JobSubTypeID,
ll.Value as JobSubType,
proj.ProjectNotes as Description,
proj.CustomerDueDate as DueDate,
STUFF((SELECT ', ' + CAST(ISNULL(ec.Firstname,'')+' '+ISNULL(ec.Surname,'') AS VARCHAR(max)) [text()]
         FROM ProjContacts pc
join EntityContact ec
ON pc.EntityContactID = ec.EntityContactID
         WHERE ProjectID = proj.ProjectID
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as EntityContacts,
proj.DateAdded as DateCreated,
proj.CompletionNotes,
proj.DateStart,
proj.DateEnd,
proj.MasterAssetID,
ISNULL((select (CASE WHEN a.SerialNo is null THEN '' ELSE (a.SerialNo + ' - ') END) + aas.StockDescription from AccASSET a join AccStock aas on a.StockID = aas.StockID where a.AssetID = proj.MasterAssetID),'') as AssetName,
(select top 1 ISNULL(Address1,'')+' '+ISNULL(Address2,'')+' '+ISNULL(Address3,'')+' '+ISNULL(City,'')
+' '+ISNULL(Region,'')+' ' +ISNULL(Code,'')+' '+ISNULL(Country,'')
from EntityAddress 
where EntityID=proj.EntityID
order by Case when IsDefault=1 then 1   
when AddressType='Physical' then 2 
else 3 end) as Address,
(select top 1 ISNULL(Address1,'')+' '+ISNULL(Address2,'')+' '+ISNULL(Address3,'')+' '+ISNULL(City,'')
+' '+ISNULL(Region,'')+' ' +ISNULL(Code,'')+' '+ISNULL(Country,'')
from JobAddress 
where ProjectID = proj.ProjectID) as JobAddress,
(select top 1 eaz.ZoneName
from EntityAddress ea
left join EntityAddressZone eaz
on ea.ZoneID = eaz.EntityAddressZoneID 
where ea.EntityID=proj.EntityID
order by Case when IsDefault=1 then 1   
when AddressType='Physical' then 2 
else 3 end) as Zone,
CONVERT(int,proj.SupplierID) as SupplierID,
supplier.Company as Supplier,
STUFF((SELECT ', ' + CAST(ISNULL(md.Serialno,'') AS VARCHAR(max)) [text()]
         FROM JobMachine jm
join MachineDetails md
ON jm.MachineID = md.MachineConfigID
         WHERE jm.JOBID = proj.ProjectID AND jm.EntityID = proj.EntityID
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as MachineSerialNumbers,
	   STUFF((SELECT ', ' + CAST(ISNULL(l.Value,'') AS VARCHAR(max)) [text()]
         FROM JobMachine jm
join MachineDetails md
ON jm.MachineID = md.MachineConfigID
Left Join Lookup l on md.MachineMakeID = l.LookupID
         WHERE jm.JOBID = proj.ProjectID AND jm.EntityID = proj.EntityID
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as MachineMakeAndModel,
		STUFF((SELECT ', ' + CAST(ISNULL(md.MachineNumber +' - ' + md.MachineDescription,'') AS VARCHAR(max)) [text()]
         FROM JobMachine jm
join MachineDetails md
ON jm.MachineID = md.MachineConfigID
         WHERE jm.JOBID = proj.ProjectID AND jm.EntityID = proj.EntityID
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as MachineNumberAndDescription,
proj.ClientPO,
proj.DivID,
((select top 1 
STUFF(
ISNULL(',' + (case when Monday=1 then 'Mon' else null end), '') + 
  ISNULL(',' + (case when Tuesday=1 then 'Tue' else null end), '') + 
  ISNULL(',' + (case when Wednesday=1 then 'Wed' else null end), '') + 
ISNULL(',' + (case when Thursday=1 then'Thu' else null end ), '') +
ISNULL(',' + (case when Friday=1 then'Fri'else null end), '') +
ISNULL(',' + (case when Saturday=1 then 'Sat' else null end), '') +
ISNULL(',' + (case when Sunday=1 then'Sun' else null end ), ''),1,1,'') as [CommentDetails]
from EntityContactDays erd where EntityContactID = (select top 1 EntityContactID from EntityContact where EntityID = proj.EntityID))+
(select top 1 (case when (AvailableTimeFrom is not null or AvailableTimeTo is not null) 
then ' ('+CONVERT(varchar(15),AvailableTimeFrom,100)+'-'+CONVERT(varchar(15),AvailableTimeTo,100)+')' else '' end) 
from EntityContact where EntityID = proj.EntityID)) as ClientAvailableDays,
v.VehicleRegNo + ISNULL(' - ' + v.VehicleMake,'') + ISNULL(' - ' + v.VehicleModel,'') as VehicleName,
proj.Vehicle,
proj.InvoiceEntityID,
IE.Company as InvoiceEntity,
IE.accountnum as InvoiceEntityAccountNo,
cb.FirstName +' '+cb.Surname as CreatedBy,
STUFF((SELECT Distinct ',' + CAST(jt.StaffID AS nvarchar(max)) [text()]
         FROM JobTechnician jt
         WHERE ProjectID = proj.ProjectID and jt.IsEngineer=1
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,1,'') as EngineerIDS,
STUFF((SELECT Distinct ', ' + CAST(s.Firstname+' '+s.Surname AS VARCHAR(max)) [text()]
         FROM JobTechnician jt
join Staff s
ON jt.StaffID = s.StaffID
         WHERE ProjectID = proj.ProjectID and jt.IsEngineer=1
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as JobEngineers,
proj.CreatedFromProjectID,
hc.Company as HoldingCompany,
proj.ProjPriority,
pp.Value as PriorityName,
proj.LeadID,
proj.AdditionalDate1,
proj.AdditionalDate2,
proj.AdditionalDate3,
proj.SalesRegionID,
sr.Value as SalesRegion
from Projects proj
left join Staff stf on proj.ProjectManagerID = stf.StaffID
left join Users cb on proj.CreatedBy = cb.UserID
left join lookup st on proj.ProjectStateID = st.LookupID
left join Entity comp on proj.EntityID = comp.EntityID
left join Entity IE on proj.InvoiceEntityID = IE.EntityID
left join Entity hc on comp.AlternateCompanyID = hc.EntityID
left join lookup jt on proj.ProjectTypeID = jt.LookupID
left join LinkLookup ll on proj.ProjectSubTypeID = ll.LinkLookupID
left join (select * from Entity sup where IsSupplier=1) supplier on proj.SupplierID = supplier.EntityID
left join V_VEHICLE_LIST v on proj.Vehicle = v.ID
left join lookup pp on proj.ProjPriority = pp.LookupID
left join lookup sr on proj.SalesRegionID = sr.LookupID
Left join (select tm.ID,tm.TemplateRecordID from RecordTemplate tm JOIN UserModule um on tm.UserModuleID = um.UserModuleId AND um.ModuleName = 'JOBS') temp on proj.ProjectID = temp.TemplateRecordID
where proj.isJob = 1 AND temp.ID IS NULL
GO