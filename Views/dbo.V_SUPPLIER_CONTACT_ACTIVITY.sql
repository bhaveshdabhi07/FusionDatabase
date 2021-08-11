SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_SUPPLIER_CONTACT_ACTIVITY]
AS
SELECT  [Key],LD.Value as [Division], DivID , Type,  SubType, [Description],EntityContactID, IsSupplier,
Case when A.AssignedTo < 0 then convert(varchar,abs(A.AssignedTo)) + ' Assignees' ELSE U.Assignee END as [Assignee],U.UserID,
convert(varchar,[Date],111) + ' ' + convert(varchar,[Date],108) as [Date],
Status 
FROM 
(
--Actions
SELECT convert(varchar, ActivityID)  as [key] , AddedByID as [CreatedBy], A.Entityid as [EntityID],  A.Entitycontactid as [EntityContactID], entitycontact.issupplier as [IsSupplier], 'Action' as [Type],
L.Value as [SubType],UserID as [AssignedTo],A.Comments as [Description], A.DateAdded as [DateCreated], DateAction as [Date],LO.Value as [Status],DivID
FROM Activity A
LEFT JOIN Lookup L ON A.ActivityTypeID = L.LookupID
LEFT JOIN Lookup LO ON A.ActivityOutcomeID = LO.LookupID
LEFT JOIN entitycontact ON entitycontact.EntityContactID = A.EntityContactID
Where entitycontact.IsSupplier = 1
 
UNION ALL

--Calls
SELECT convert(varchar, CallLogID) + '' + case isnull(AdvCall,0) when 0 then '' ELSE '' END as [key],
CallCreatorID, EC.EntityID as [EntityID], entitycontact.issupplier as [IsSupplier], CL.EntityContactID as [EntityContactID],case isnull(AdvCall,0) when 0 then '' ELSE '' END, L.Value,
Userid, CallDescription, null, CallDate, LO.Value,DivID
FROM CallLog CL
LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC ON  CL.EntityContactID = EC.entityContactID
LEFT JOIN Lookup L ON CL.CallTypeID = L.LookupID
LEFT JOIN Lookup LO ON CL.BusResID = LO.LookupID
LEFT JOIN entitycontact ON entitycontact.EntityContactID = CL.EntityContactID
Where entitycontact.IsSupplier = 1


UNION ALL

--Appointments
SELECT convert(varchar, AppointmentID) + '' as [key], CreateUserID, A.Entityid as [EntityID], entitycontact.issupplier as [IsSupplier], A.EntityContactID as [EntityContactID], 'Appointment',L.Value,ForUserID, Subject , 
null, [Date], case when [Date] < getdate() then 'Passed' ELSE convert(varchar,datediff(d,  GetDate(),[Date])) + ' day(s) to go'  end,U.DefaultDivisionID
FROM Appointment A
LEFT JOIN Lookup L ON A.ClientRelID = L.LookupID
LEFT JOIN (SELECT UserID, DefaultDivisionID FROM Users) U ON A.ForuserID = U.UserID
LEFT JOIN entitycontact ON entitycontact.EntityContactID = A.EntityContactID
Where entitycontact.IsSupplier = 1

UNION ALL

--Tasks
SELECT convert(varchar, T.TaskReminderID) + '' as [key], CreateByID, EC.Entityid as [EntityID], entitycontact.issupplier as [IsSupplier], T.Entitycontactid as [EntityContactID], 'Task', '',
isnull(DeveloperID, -1 * NoOfAssignees), --Uses negatives to denote multiple assignees
TaskName, null, TaskDate, convert(varchar,isnull(percentageid,0)) + '% completed' ,DivID
FROM TaskReminder T
LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC ON  T.EntityContactID = EC.entityContactID
LEFT JOIN (SELECT TaskReminderID, count(DeveloperID) as [NoOfAssignees] FROM DeveloperTasks Group By TaskReminderID having  count(DeveloperID) > 1) DT1
ON T.Taskreminderid= DT1.TaskReminderID
LEFT JOIN (SELECT TaskReminderID, DeveloperID  FROM DeveloperTasks ) DT2
ON T.Taskreminderid= DT2.TaskReminderID and DT1.TaskReminderID is null
LEFT JOIN entitycontact ON entitycontact.EntityContactID = T.EntityContactID
Where entitycontact.IsSupplier = 1

UNION ALL

--Sub Tasks
SELECT convert(varchar, ActionID) + ''  as [key], CreateByID, EC.Entityid as [EntityID], entitycontact.issupplier as [IsSupplier], T.Entitycontactid as [EntityContactID], 'Sub Task', l.value,A.AssignedTo,
A.comments, null, NextActionDate, convert(varchar,isnull(A.percentageid,0)) + '% completed' ,DivID
FROM Actions A
LEFT JOIN TaskReminder T ON A.TaskReminderID = T.TaskReminderID
LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC ON  T.EntityContactID = EC.entityContactID
LEFT JOIN Lookup L ON A.bittypeID = l.Lookupid
LEFT JOIN entitycontact ON entitycontact.EntityContactID = T.EntityContactID
Where entitycontact.IsSupplier = 1

UNION ALL 

--Tickets
SELECT convert(varchar, T.TicketID) + ''  as [key],  LogByID, T.Entityid as [EntityID], entitycontact.issupplier as [IsSupplier], TC.EntitycontactID as [EntityContactID], 'Ticket',TicketType,UserID, tMessage,
DateCaptured,DateCaptured,tStatus,DivID
FROM Tickets T
LEFT JOIN (SELECT  max(entitycontactid) as [EntitycontactID], TicketID FROM TicketContacts Group by Ticketid) TC
ON T.TicketID = TC.TicketID
LEFT JOIN entitycontact ON entitycontact.EntityContactID = TC.EntityContactID
Where entitycontact.IsSupplier = 1

UNION ALL

--Jobs
SELECT convert(varchar, P.ProjectID) + ''  as [key] , ProjectManagerID, P.Entityid as [EntityID], entitycontact.issupplier as [IsSupplier], P.EntitycontactID as [EntityContactID], 'Job',l.value, U.UserID,ProjectName, 
P.dateAdded, P.DateAdded, LS.Value, P.DivID
FROM Projects P
Left JOIN lookup L ON P.ProjectTypeID = L.LookupID
LEFT JOIN (SELECT UserID, StaffID FROM Users) U ON P.TechnicianID = U.StaffID
LEFT JOIN Lookup LS ON P.projectstateid = LS.LookupID
LEFT JOIN (SELECT UserID, DefaultDivisionID FROM Users) UD ON P.ProjectManagerID = UD.UserID
LEFT JOIN entitycontact ON entitycontact.EntityContactID = P.EntityContactID
Where entitycontact.IsSupplier = 1
AND isnull(IsJob,0) = 1


UNION ALL

--Projects
SELECT convert(varchar, P.ProjectID) + ':' + convert(varchar, pe.AttendeeID) + '' as [key], ProjectManagerID, pe.EntityID as [EntityID],  entitycontact.issupplier as [IsSupplier], pe.EntityContactID as [EntityContactID], 'Project', L.value,U.UserID, ProjectName + ' - ' + [Attendee] ,
convert(varchar,PDED.[Event Date], 111) as [Date],convert(varchar,PDED.[Event Date], 111) as [Start Date],null,null
FROM Projects P
LEFT JOIN lookup L ON P.ProjectTypeID = L.LookupID
LEFT JOIN (SELECT UserID, StaffID FROM Users) U ON P.ProjectID = U.StaffID
LEFT JOIN ProjectAttendee pe on pe.projectid = p.projectid
LEFT JOIN (SELECT EntitycontactID, ISNULL(Firstname, '') + ' ' + ISNULL(Surname, '') as [Attendee] FROM Entitycontact) EC ON EC.EntityContactID = PE.EntityContactID
left join (SELECT ProjectID, Min(ProjDate) as [Start Date] FROM ProjectDates group by ProjectID) PDS
ON p.ProjectID  = PDS.ProjectID
left join (SELECT ProjectID, Max(ProjDate) as [End Date] FROM ProjectDates group by ProjectID) PDE
ON p.ProjectID  = PDE.ProjectID
left join (SELECT ProjectID, min(ProjDate) as [Event Date] FROM ProjectDates where Descr like 'Event Date' group by ProjectID) PDED
ON p.ProjectID  = PDED.ProjectID
LEFT JOIN entitycontact ON entitycontact.EntityContactID = P.EntityContactID
Where entitycontact.IsSupplier = 1
AND ISNULL(pe.hasattended, 0) = 1

)A
LEFT JOIN Lookup LD ON A.DivID = LD.LookupID
LEFT JOIN (SELECT UseriD, isnull(Firstname, '') + ' ' + isnull(surname,'') as [Assignee] From Users ) U ON A.AssignedTo = U.UserID
GO