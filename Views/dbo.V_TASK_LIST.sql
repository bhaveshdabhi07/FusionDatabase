SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE View [dbo].[V_TASK_LIST]
as
select 
a.ticketID as TicketID ,
a.EntityID as EntityID,
a.EntityTypeID,
a.IsMiTask,
a.EntitySubtypeID,
tc.EntityContactID as EntityContactID,
a.userID as UserID,
a.LogByID as LogByID,
a.ResolutionType,
a.DivID as DivID,
div.Value as Division,
a.tStatus as tStatus,
a.tSubj as Subject,
a.Reference as Reference,
a.tResults as tResults,
a.BillingStatus,
CASE WHEN a.BillingStatus = 0
THEN 'Billable'
WHEN a.BillingStatus = 1
THEN 'Non-Billable'
ELSE
billstat.Value
end as BillingStatusName,
(select ISNULL(Sum(t.HoursDone),0) from DevAppointment da left join Timesheet t on da.DevApptID = t.DevApptID where da.GeneralDescription = a.Reference) as TotalHours,
a.LastModifiedDate as LastModifiedDate,
  a.DateCaptured as DateC,
(usr.FirstName + ' ' + usr.Surname) as LoggedBy,
STUFF((SELECT ',' + cast(t1.AssigneeID as varchar(200))
FROM TicketReportAssignee t1
join Staff t2
on t1.AssigneeID =t2.StaffID
where t1.TicketID = a.ticketID
order by t2.Firstname,t2.Surname
FOR XML PATH ('')), 1, 1, '') as Assignto,
STUFF((SELECT ',' + (u1.Firstname+' '+u1.Surname)
FROM TicketReportAssignee t1
join Users u1 
on t1.AssigneeID =u1.UserID
join Staff t2
on u1.StaffID =t2.StaffID
where t1.TicketID = a.ticketID
order by u1.Firstname,u1.Surname
FOR XML PATH ('')), 1, 1, '') as AssigntoNames,
STUFF((SELECT ',' + cast(t3.AssigneeID as varchar(200))
FROM TicketAssignee t3
join Users u2 
on t3.AssigneeID =u2.UserID
join Staff t4
on u2.StaffID =t4.StaffID
where t3.TicketID = a.ticketID
order by u2.Firstname,u2.Surname
FOR XML PATH ('')), 1, 1, '') as TaskAssignto,
STUFF((SELECT ',' + (u3.Firstname+' '+u3.Surname)
FROM TicketAssignee t5
join Users u3 
on t5.AssigneeID =u3.UserID
join Staff t6
on u3.StaffID =t6.StaffID
where t5.TicketID = a.ticketID
order by u3.Firstname,u3.Surname
FOR XML PATH ('')), 1, 1, '') as TaskAssigntoNames,
STUFF((SELECT ',' + (u4.Firstname+' '+u4.Surname + '~'+t2.StaffPicture)
FROM TicketAssignee t1
join Users u4 
on t1.AssigneeID =u4.UserID
join Staff t2
on u4.StaffID =t2.StaffID
where t1.TicketID = a.ticketID
order by u4.Firstname,u4.Surname
FOR XML PATH ('')), 1, 1, '') as TaskAssigntoNamesWithImages,
  ent.Company as Company,
  (ec.FirstName + ' ' + ec.Surname) as Contact,
  ec.Email as ContactEmail,
  ec.Phone1 as ContactTel,
  tt.Value as TicketType,
  tt.LookupID as TicketTypeID,
  ts.Value as CurrentStatus,
  pt.Value as ProblemType,
  pt.LookupID as ProblemTypeID,
  t.Value  as Client,
  st.Value as SubClient,
  a.ReminderDateTime as DateR,
  (md.MachineNumber + ' - ' + md.MachineDescription) as Machine,
  md.MachineConfigID as MachineID,
  md.MachineDescription as MachineDescription,
  md.MachineNumber as MachineNumber,
  md.Serialno as Serialno,
  sd.StockDescription as StockDescription,
  (Select sum(HoursDone) from Timesheet ta join DevAppointment da on ta.DevApptID = da.DevApptID 
where da.GeneralDescription = CONVERT(varchar(MAX), a.ticketID)) as Hours,
a.tMessage as Description,
sev.Value as Severity,
a.percentageComplete,
a.SeverityID,
(select top 1 ISNULL(Address1,'') + ISNULL(Address2,'') + ISNULL(Address3,'') from EntityAddress where EntityID = a.EntityID) as AccountAddress,
a.ticketIDLink
from Tickets a
LEFT JOIN (select 
                        DA.GeneralDescription,
                        ISNULL(Sum(t.HoursDone),0) AS HRS
                  from DevAppointment da 
                  left join Timesheet t 
                        on da.DevApptID = t.DevApptID 
                  GROUP BY DA.GeneralDescription
            ) DA
            ON da.GeneralDescription = a.Reference
            
left join TicketMachine tm
   on a.ticketID = tm.TicketID
left join MachineDetails md
on tm.MachineID = md.MachineConfigID
left join AccStock sd
on md.StockID = sd.StockID
left join Users usr
on a.LogByID = usr.UserID
left join Users assn
on a.userID = assn.UserID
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
left join  Lookup t
on a.EntityTypeID = t.LookupID
left join Lookup st
on a.EntitySubtypeID = st.LookupID
left join Lookup sev
on a.SeverityID = sev.LookupID
left join Lookup div
on a.DivID = div.LookupID
left join Lookup billstat
on a.BillingStatus = billstat.LookupID
left join Lookup pt
on Convert(int,a.ProbType) = pt.LookupID
GO