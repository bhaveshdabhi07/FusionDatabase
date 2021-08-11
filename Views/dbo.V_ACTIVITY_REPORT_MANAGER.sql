SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_ACTIVITY_REPORT_MANAGER]
AS
SELECT distinct [Key],ID,DivID,LD.Value as [Division] , [ActivityType], SubType, [Description], Subject,
Case when A.AssignedTo < 0 then convert(varchar,abs(A.AssignedTo)) + ' Assignees' ELSE U.Assignee END as [Assignee],[AssignedTo],
convert(varchar,[Date],111) + ' ' + convert(varchar,[Date],108) as [Date],
Status, [AddedByID], [AddedBy], EntityID,Company,[Client]
FROM 
(

--Actions
SELECT 
                convert(varchar, ActivityID) + '##Action' as [key] , ActivityID as [ID],
                AddedByID as [AddedByID], 
                A.EntityID,'Action' as [ActivityType], Company,
                A.Entitycontactid, EC.FirstName + ' ' + EC.Surname as [Client], 
                'Action' as [Type],
                L.Value as [SubType],
                U.UserID as [AssignedTo],
                Comments as [Description],
                '' as [Subject], 
                DateAdded as [DateCreated], 
                DateAction as [Date],
                LO.Value as [Status],DivID, U.Firstname + ' ' + U.Surname as [AddedBy]
FROM Activity A
LEFT JOIN Lookup L ON A.ActivityTypeID = L.LookupID
LEFT JOIN Lookup LO ON A.ActivityOutcomeID = LO.LookupID
LEFT JOIN (Select userid, firstname, surname from users) U on U.userid = A.addedbyid
LEFT JOIN (Select EntityID, Company from Entity) ETY on ETY.EntityID = A.EntityID
LEFT JOIN (Select EntityContactID, FirstName, Surname from EntityContact) EC on EC.EntityContactID = A.EntityContactID

UNION ALL

--Calls
SELECT 
                convert(varchar, CallLogID) + '##' + case isnull(AdvCall,0) when 0 then 'Call' ELSE 'AdvancedCall' END as [key],CallLogID as [ID],
                CallCreatorID, 
                EC.EntityID, 'AdvancedCall' as [ActivityType],Company,
                CL.EntityContactID,EC.FirstName + ' ' + EC.Surname as [Client], 
                case isnull(AdvCall,0) when 0 then 'Call' ELSE 'Advanced Call' END, 
                L.Value,
                U.Userid, 
                CallDescription, 
                callsubject as [Subject],
                null, 
                CallDate, 
                LO.Value AS [Status],
                DivID, U.firstname + ' ' + u.surname as [AddedBy]
FROM CallLog CL
LEFT JOIN (SELECT EntityContactID, EntityID, FirstName, Surname FROM EntityContact) EC ON  CL.EntityContactID = EC.entityContactID
LEFT JOIN Lookup L ON CL.CallTypeID = L.LookupID
LEFT JOIN Lookup LO ON CL.BusResID = LO.LookupID
LEFT JOIN (Select userid, firstname, surname from users) U on U.userid = CL.callcreatorid
LEFT JOIN (Select EntityID, Company from Entity) ETY on ETY.EntityID = EC.EntityID

UNION ALL

--Appointments
SELECT 
    convert(varchar, AppointmentID) + '##Appointment' as [key], AppointmentID AS [ID],
    CreateUserID, 
    A.Entityid, 'Appointment' as [ActivityType],Company,
    apc.EntityContactID,EC.FirstName + ' ' + EC.Surname as [Client], 
    'Appointment',
    L.Value,
    ForUserID,
    left(notes,1000), 
    Subject , 
    null, 
    [Date], 
    case when [Date] < getdate() then 'Passed' ELSE convert(varchar,datediff(d,  GetDate(),[Date])) + ' day(s) to go'  end AS [Status],
    U.DefaultDivisionID, UN.firstname + ' ' + un.surname as [AddedBy]
FROM Appointment A
LEFT JOIN Lookup L ON A.ClientRelID = L.LookupID
LEFT JOIN (SELECT UserID, DefaultDivisionID FROM Users) U ON A.ForuserID = U.UserID
LEFT JOIN (Select Entitycontactid,apptid from appointmentcontacts) apc on apc.apptid = a.appointmentid
LEFT JOIN (Select userid, firstname, surname from users) UN on UN.userid = A.createuserid
LEFT JOIN (Select EntityID, Company from Entity) ETY on ETY.EntityID = A.EntityID
LEFT JOIN (Select EntityContactID, FirstName, Surname from EntityContact) EC on EC.EntityContactID = A.EntityContactID

UNION ALL

--Tasks
SELECT 
                convert(varchar, T.TaskReminderID) + '##Task' as [key], T.TaskReminderID AS [ID],
                CreateByID, 
                EC.Entityid,'Task' as [ActivityType],Company, 
                T.Entitycontactid, EC.FirstName + ' ' + EC.Surname as [Client],
                'Task', 
                '',
                isnull(DeveloperID, -1 * NoOfAssignees), --Uses negatives to denote multiple assignees
                TaskName, 
                '' ,
                null, 
                TaskDate, 
                convert(varchar,isnull(percentageid,0)) + '% completed' AS [Status],
                DivID, u.firstname + ' ' + u.surname as [AddedBy]
FROM TaskReminder T
LEFT JOIN (SELECT EntityContactID, EntityID, FirstName, Surname FROM EntityContact) EC ON  T.EntityContactID = EC.entityContactID
LEFT JOIN (SELECT TaskReminderID, count(DeveloperID) as [NoOfAssignees] FROM DeveloperTasks Group By TaskReminderID having  count(DeveloperID) > 1) DT1
ON T.Taskreminderid= DT1.TaskReminderID
LEFT JOIN (SELECT TaskReminderID, DeveloperID  FROM DeveloperTasks ) DT2
ON T.Taskreminderid= DT2.TaskReminderID and DT1.TaskReminderID is null
LEFT JOIN (Select userid, firstname, surname from users) U on U.userid = T.createbyid
LEFT JOIN (Select EntityID, Company from Entity) ETY on ETY.EntityID = EC.EntityID


UNION ALL

--Sub Tasks
SELECT 
                convert(varchar, ActionID) + '##SubTask'  as [key], ActionID AS [ID],
                CreateByID, 
                EC.Entityid, 'SubTask' as [ActivityType],Company,
                T.Entitycontactid, EC.FirstName + ' ' + EC.Surname as [Client],
                'Sub Task', 
                l.value,
                A.AssignedTo,
                comments, 
                null, 
                null,
                NextActionDate, 
                convert(varchar,isnull(A.percentageid,0)) + '% completed' AS [Status],
                DivID,'' as [AddedBy]
FROM Actions A
LEFT JOIN TaskReminder T ON A.TaskReminderID = T.TaskReminderID
LEFT JOIN (SELECT EntityContactID, EntityID, FirstName, Surname FROM EntityContact) EC ON  T.EntityContactID = EC.entityContactID
LEFT JOIN Lookup L ON A.bittypeID = l.Lookupid
LEFT JOIN (Select EntityID, Company from Entity) ETY on ETY.EntityID = EC.EntityID
--LEFT JOIN (Select userid, firstname, surname from users) U on U.userid = CL.callcreatorid


UNION ALL 

--Tickets
SELECT 
                convert(varchar, T.TicketID) + '##Ticket'  as [key],  T.TicketID AS [ID],
                LogByID, 
                T.Entityid,'Ticket' as [ActivityType], Company,
                TC.EntitycontactID, EC.FirstName + ' ' + EC.Surname as [Client], 
                'Ticket',
                TicketType,
                U.UserID, 
                tMessage,
                '',
                DateCaptured,
                DateCaptured,
                L.Value AS [Status],
                DivID, u.firstname + ' ' + u.surname as [AddedBy]
FROM Tickets T
LEFT JOIN (SELECT  max(entitycontactid) as [EntitycontactID], TicketID FROM TicketContacts Group by Ticketid) TC
ON T.TicketID = TC.TicketID
LEFT JOIN (Select userid, firstname, surname from users) U on U.userid = T.logbyid
LEFT JOIN (Select EntityID, Company from Entity) ETY on ETY.EntityID = T.EntityID
LEFT JOIN (Select EntityContactID, FirstName, Surname from EntityContact) EC on EC.EntityContactID = TC.EntityContactID
LEFT JOIN Lookup L on L.LookupID = T.tStatus

UNION ALL

--Jobs
SELECT 
                convert(varchar, P.ProjectID) + '##Job'  as [key] , ProjectID AS [ID],
                ProjectManagerID, 
                P.Entityid, 'Job' as [ActivityType],Company,
                P.EntitycontactID, EC.FirstName + ' ' + EC.Surname as [Client], 
                'Job',
                l.value, 
                U.UserID,
                ProjectName, 
                projectnotes,
                dateAdded, 
                DateAdded, 
                LS.Value, 
                P.DivID, '' as [AddedBy]
FROM Projects P
Left JOIN lookup L ON P.ProjectTypeID = L.LookupID
LEFT JOIN (SELECT UserID, StaffID FROM Users) U ON P.TechnicianID = U.StaffID
LEFT JOIN Lookup LS ON P.projectstateid = LS.LookupID
LEFT JOIN (SELECT UserID, DefaultDivisionID FROM Users) UD ON P.ProjectManagerID = UD.UserID
LEFT JOIN (Select EntityID, Company from Entity) ETY on ETY.EntityID = P.EntityID
LEFT JOIN (Select EntityContactID, FirstName, Surname from EntityContact) EC on EC.EntityContactID = P.EntityContactID
--LEFT JOIN (Select userid, firstname, surname from users) U on U.userid = CL.callcreatorid

Where isnull(IsJob,0) = 1


)A
LEFT JOIN Lookup LD ON A.DivID = LD.LookupID
LEFT JOIN (SELECT UseriD, isnull(Firstname, '') + ' ' + isnull(surname,'') as [Assignee] From Users ) U ON A.AssignedTo = U.UserID


GO