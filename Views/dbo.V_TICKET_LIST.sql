SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE View [dbo].[V_TICKET_LIST]
as
select 
a.ticketID as TicketID ,
a.EntityID as EntityID,
a.userID as [AssigneeID],
ISNULL(a.EntityTypeID,ent.EntityTypeID) as EntityTypeID,
t.Value EntityTypeName,
a.IsMiTask,
ISNULL(a.EntitySubtypeID,ent.entitysubtypeid) as EntitySubtypeID,
st.Value EntitySubtypeName,
tc.EntityContactID as EntityContactID,
stf.StaffID as UserID,
a.LogByID as LogByID,
a.ResolutionType,
a.DivID as DivID,
div.Value as Division,
a.tStatus as tStatus,
a.tSubj as Subject,
a.Reference as Reference,
a.tResults as tResults,
a.BillingStatus,
a.isComplete,
a.TicketSourceID,
ticksour.Value TicketSourceName,
a.LastModifiedBy as ModifiedBy,
U.FirstName + ' ' + ISNULL(U.Surname,'') AS [ModifiedUser],
mb.StaffPicture as ModifiedByPicture,
(CASE WHEN
ISNULL(a.isComplete,0) = 1 
THEN 
DATEDIFF(d,a.DateCaptured,a.DateCompleted)
ELSE
DATEDIFF(d,a.DateCaptured,GETDATE())
END) as TicketDuration,
CASE WHEN a.BillingStatusID = 0
THEN 'Billable'
WHEN a.BillingStatusID = 1
THEN 'Non-Billable'
WHEN a.BillingStatusID = 2
THEN 'In Progress'
WHEN a.BillingStatusID = 3
THEN 'Overtime'
WHEN a.BillingStatusID = 4
THEN 'Non-Billable, No Cost'
ELSE
billstat.Value
end as BillingStatusName,
(select ISNULL(Sum(t.HoursDone),0) from DevAppointment da left join Timesheet t on da.DevApptID = t.DevApptID where da.GeneralDescription = a.Reference) as TotalHours,
a.LastModifiedDate as LastModifiedDate,
  a.DateCaptured as DateC,
(usr.FirstName + ' ' + ISNULL(usr.Surname,'')) as LoggedBy,
ls.StaffPicture as LoggedByPicture,
STUFF((SELECT ',' + cast(t1.AssigneeID as varchar(200))
FROM TicketReportAssignee t1
join Staff t2
on t1.AssigneeID =t2.StaffID
where t1.TicketID = a.ticketID
order by t2.Firstname,t2.Surname
FOR XML PATH ('')), 1, 1, '') as Assignto,
STUFF((SELECT ',' + (t2.Firstname+' '+ISNULL(t2.Surname,''))
FROM TicketReportAssignee t1
join Staff t2
on t1.AssigneeID =t2.StaffID
where t1.TicketID = a.ticketID
order by t2.Firstname,t2.Surname
FOR XML PATH ('')), 1, 1, '') as AssigntoNames,
STUFF((SELECT ',' + (t2.Firstname+' '+ISNULL(t2.Surname,'') + '~'+ ISNULL(t2.StaffPicture,''))
FROM TicketReportAssignee t1
join Staff t2
on t1.AssigneeID =t2.StaffID
where t1.TicketID = a.ticketID
order by t2.Firstname,t2.Surname
FOR XML PATH ('')), 1, 1, '') as AssigntoNamesWithImage,
  ent.Company as Company,
  (ISNULL(ec.FirstName,'') + ' ' + ISNULL(ec.Surname,'')) as Contact,
  ent.accountnum as CompanyAccountNo,
  ec.Email as ContactEmail,
  ec.Phone1 as ContactTel,
  ec.Cell as ContactCell,
  ec.Additional2 as EmployeeNumber,
  tt.Value as TicketType,
  ISNULL(tt.Colour,'#000000') as TicketTypeColor,
  tss.Value as SubStatus,
  ISNULL(tss.Colour,'#000000') as SubStatusColor,
   tsss.Value as SubSubStatus,
  ISNULL(tsss.Colour,'#000000') as SubSubStatusColor,
  tt.LookupID as TicketTypeID,
  ts.Value as CurrentStatus,
  ISNULL(pt.Value,a.ProbType) as ProblemType,
  a.ProbSubType as ProblemSubType,
  link.Value as ProblemSubTypeName,
  ISNULL(pt.Value,a.ProbType) as ProblemTypeName,
  ptype.LookupID as ProblemTypeID,
  t.Value  as Client,
  st.Value as SubClient,
  a.ReminderDateTime as DateR,
  (ISNULL(md.MachineNumber,'') + ISNULL((' - ' + md.MachineDescription),'')) as Machine,
  md.MachineConfigID as MachineID,
  md.MachineDescription as MachineDescription,
  md.MachineNumber as MachineNumber,
  md.Serialno as Serialno,
  sd.StockDescription as StockDescription,
(Select sum(HoursDone) from Timesheet ta join DevAppointment da on ta.DevApptID = da.DevApptID 
where da.GeneralDescription = CONVERT(varchar(MAX), a.ticketID)) as Hours,
a.tMessage as Description,
sev.Value as Severity,
 ISNULL(sev.Colour,'#000000') as SeverityColor,
a.percentageComplete,
a.SeverityID,
(select top 1 ISNULL(Address1,'') + ISNULL(Address2,'') + ISNULL(Address3,'') from EntityAddress where EntityID = a.EntityID) as AccountAddress,
a.ticketIDLink,
stf.FirstName + ' ' + ISNULL(stf.Surname,'') as assignUser,
stf.StaffPicture as assignUserImage,
(select TOP 1 uu.FirstName  +' '+ISNULL(uu.Surname,'') + (CASE WHEN ss.StaffPicture IS NOT NULL THEN '~' + ss.StaffPicture ELSE '' END) 
from ticketStatus_log tsl join Users uu on tsl.userID = uu.UserID left join Staff ss on uu.StaffID = ss.StaffID where tsl.TicketID=a.ticketID order by tsl.Date) as CreatedBy,
a.DateCompleted,
(CASE WHEN a.ResolutionType IS NOT NULL THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsResolutionEnable,
a.PriorityID,
pr.Value as [Priority],
ISNULL(pr.Colour,'#000000') as PriorityColor,
P.projectID as ProjectID,
P.ProjectName,
m.ModuleID,
m.ModuleName,
m.BillingStatusID,
ISNULL(P.isJob,0) as IsJob,
a.SubStatusID,
a.SubSubStatusID,
a.DepartmentID,
dep.Value as DepartmentName,
a.IsArchived,
a.ReportedProblemType,
a.ReportedProblemSubType,
RPT.Value as ReportedProblemTypeName,
RPST.Value as ReportedProblemSubTypeName,
a.AdditionalText1,
a.AdditionalText2,
ent.Fax CompanyFax,
a.FleetInsuranceClaimID,
iif(fln.FleetInsuranceClaimID is not null,fln.ClaimDescription +' (Fleet ID: ' + cast(fln.FleetID as nvarchar(10)) + ')','') FleetInsuranceClaimName,
a.TicketSubTypeID,
 tst.Value as TicketSubType,
  ISNULL(tst.Colour,'#000000') as TicketSubTypeColor,
a.TicketSubSubTypeID,
   tsst.Value as TicketSubSubType,
  ISNULL(tsst.Colour,'#000000') as TicketSubSubTypeColor,
a.SalesRegionID,
SRG.Value as SalesRegionName,
STUFF((SELECT ',' + sll.Value
FROM SubLinkLookup sll
where sll.LinkedTo = a.ticketID AND sll.Class = 'TicketConfig'
FOR XML PATH ('')), 1, 1, '') as TicketConfigStr,
a.TicketManagerID,
tman.Firstname + ' ' + ISNULL(tman.Surname,'') as TicketManager,
tman.StaffPicture as TicketManagerPicture,
a.AdditionalDate1,
a.AdditionalDate2,
a.AdditionalDate3,
a.LinkedStaffID,
lstf.Firstname + ' ' + ISNULL(lstf.Surname,'') as LinkedStaff,
lstf.StaffPicture as LinkedStaffPicture,
a.BillingStatusID as TicketBillingStatusID,
a.AdditionalLookup1,
ad1.Value as AdditionalLookup1Name,
a.AdditionalLookup2,
ad2.Value as AdditionalLookup2Name,
a.AdditionalLookup3,
ad3.Value as AdditionalLookup3Name
from Tickets a
left join TicketMachine tm
   on a.ticketID = tm.TicketID
left join MachineDetails md
on tm.MachineID = md.MachineConfigID
left join AccStock sd
on md.StockID = sd.StockID
left join Users usr
on a.LogByID = usr.UserID
left join Staff ls
on usr.StaffID = ls.StaffID
left join Users assn
on a.userID = assn.UserID
left join Staff stf
on assn.StaffID = stf.StaffID
left join Staff tman
on a.TicketManagerID = tman.StaffID
left join Entity ent
on a.EntityID = ent.EntityID
left join TicketContacts tc
on a.ticketID = tc.TicketID
left join EntityContact ec
on tc.EntityContactID = ec.EntityContactID
left join  Lookup tt
on a.TicketType = tt.LookupID
left join Lookup ts
on a.tStatus = ts.LookupID
left join LinkLookup tss
on a.SubStatusID = tss.LinkLookupID
left join LinkLookup tsss
on a.SubSubStatusID = tsss.LinkLookupID
left join Lookup RPT
	on a.ReportedProblemType = RPT.LookupID 
	AND RPT.Class = 'ReportedProblemType'
left join LinkLookup RPST
	on a.ReportedProblemSubType = RPST.LinkLookupID 
left join  Lookup t
on ISNULL(a.EntityTypeID,ent.EntityTypeID) = t.LookupID
left join LinkLookup st
on ISNULL(a.EntitySubtypeID,ent.entitysubtypeid) = st.LinkLookupID
left join Lookup sev
on a.SeverityID = sev.LookupID
left join Lookup pt
on (CASE ISNUMERIC(a.ProbType) WHEN 1 THEN Convert(int,a.ProbType) ELSE 0 END) = pt.LookupID
left join (select * from Lookup where Class = 'ProblemType') ptype
on ISNULL(pt.Value,a.ProbType) = ptype.Value
left join Lookup div
on a.DivID = div.LookupID
left join LinkLookup link
on a.ProbSubType = link.LinkLookupID
left join Lookup billstat
on a.BillingStatusID = billstat.LookupID
Left Join USers U
ON A.LastModifiedBy = U.UserID
left join Staff mb
on U.StaffID = mb.StaffID
left join Lookup ticksour
on a.TicketSourceID = ticksour.LookupID
left join Lookup pr
on a.PriorityID = pr.LookupID
left join LinkLookup tst
on a.TicketSubTypeID = tst.LinkLookupID
left join LinkLookup tsst
on a.TicketSubSubTypeID = tsst.LinkLookupID
Left Join (SELECT ProjectID,TicketID,ProjectName,isJob FROM Projects) p
ON a.projectID=P.ProjectID or a.ticketID=p.TicketID
Left Join (SELECT ModuleID,ModuleName,BillingStatusID FROM Modules) m
ON a.ModuleID=m.ModuleID
left join Lookup dep
on a.DepartmentID = dep.LookupID AND dep.Class = 'jobdepartment'
left join FleetInsuranceClaim fln
on a.FleetInsuranceClaimID = fln.FleetInsuranceClaimID
Left Join Lookup SRG
ON a.SalesRegionID = SRG.LookupID
left join Staff lstf
on a.LinkedStaffID = lstf.StaffID
left join Lookup ad1
on a.AdditionalLookup1 = ad1.LookupID
left join Lookup ad2
on a.AdditionalLookup2 = ad2.LookupID
left join Lookup ad3
on a.AdditionalLookup3 = ad3.LookupID
GO