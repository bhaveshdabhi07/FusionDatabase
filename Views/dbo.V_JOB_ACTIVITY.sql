SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_JOB_ACTIVITY]
AS


SELECT distinct [Key],LD.Value as [Division] ,[ProjectID], Type, SubType, [Description], Subject,
Case when A.AssignedTo < 0 then convert(varchar,abs(A.AssignedTo)) + ' Assignees' ELSE U.Assignee END as [Assignee],
[AssignedTo],
convert(varchar,[Date],101) + ' ' + convert(varchar,[Date],108) as [Date],
[Status], [CreatedBy]
FROM
(
--Actions
SELECT
                convert(varchar, ActivityID) + '##Action' as [key] ,
                AddedByID as [CreatedBy],
                Entityid,null as [ProjectID],
                Entitycontactid,
                'Action' as [Type],
                L.Value as [SubType],
                U.UserID as [AssignedTo],
                Comments as [Description],
                '' as [Subject],
                DateAdded as [DateCreated],
                DateAction as [Date],
                LO.Value as [Status],DivID, U.Firstname + ' ' + U.Surname as [Created By]
FROM Activity A
LEFT JOIN Lookup L ON A.ActivityTypeID = L.LookupID
LEFT JOIN Lookup LO ON A.ActivityOutcomeID = LO.LookupID
LEFT JOIN (Select userid, firstname, surname from users) U on U.userid = A.addedbyid

UNION ALL

--Calls
SELECT
                convert(varchar, CallLogID) + '##' + case isnull(AdvCall,0) when 0 then 'Call' ELSE 'AdvancedCall' END as [key],
                CallCreatorID,
                EntityID,null as [ProjectID],
                CL.EntityContactID,
                case isnull(AdvCall,0) when 0 then 'Call' ELSE 'Advanced Call' END,
                L.Value,
                U.Userid,
                CallDescription,
                callsubject as [Subject],
                null,
                CallDate,
                LO.Value,
                DivID, U.firstname + ' ' + u.surname as [Created BY]
FROM CallLog CL
LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC ON  CL.EntityContactID = EC.entityContactID
LEFT JOIN Lookup L ON CL.CallTypeID = L.LookupID
LEFT JOIN Lookup LO ON CL.BusResID = LO.LookupID
LEFT JOIN (Select userid, firstname, surname from users) U on U.userid = CL.callcreatorid

UNION ALL

--Appointments
SELECT
    convert(varchar, AppointmentID) + '##Appointment' as [key],
    CreateUserID,
    Entityid, ProjectID,
    apc.EntityContactID,
    'Appointment',
    L.Value,
    ForUserID,
    notes,
    Subject ,
    null,
    [Date],
    case when [Date] < getdate() then 'Passed' ELSE convert(varchar,datediff(d,  GetDate(),[Date])) + ' day(s) to go'  end,
    U.DefaultDivisionID, UN.firstname + ' ' + un.surname as [Created By]
FROM Appointment A
LEFT JOIN Lookup L ON A.ClientRelID = L.LookupID
LEFT JOIN (SELECT UserID, DefaultDivisionID FROM Users) U ON A.ForuserID = U.UserID
LEFT JOIN (Select Entitycontactid,apptid from appointmentcontacts) apc on apc.apptid = a.appointmentid
LEFT JOIN (Select userid, firstname, surname from users) UN on UN.userid = A.createuserid

UNION ALL

--Tasks
SELECT
                convert(varchar, T.TaskReminderID) + '##Task' as [key],
                CreateByID,
                Entityid,ProjectID,
                T.Entitycontactid,
                'Task',
                '',
                isnull(DeveloperID, -1 * NoOfAssignees), --Uses negatives to denote multiple assignees
                TaskName,
                '' ,
                null,
                TaskDate,
                convert(varchar,isnull(percentageid,0)) + '% completed' ,
                DivID, u.firstname + ' ' + u.surname as [Created By]
FROM TaskReminder T
LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC ON  T.EntityContactID = EC.entityContactID
LEFT JOIN (SELECT TaskReminderID, count(DeveloperID) as [NoOfAssignees] FROM DeveloperTasks Group By TaskReminderID having  count(DeveloperID) > 1) DT1
ON T.Taskreminderid= DT1.TaskReminderID
LEFT JOIN (SELECT TaskReminderID, DeveloperID  FROM DeveloperTasks ) DT2
ON T.Taskreminderid= DT2.TaskReminderID and DT1.TaskReminderID is null
LEFT JOIN (Select userid, firstname, surname from users) U on U.userid = T.createbyid


UNION ALL

--Sub Tasks
SELECT
                convert(varchar, ActionID) + '##SubTask'  as [key],
                CreateByID,
                Entityid,  null as [ProjectID],
                T.Entitycontactid,
                'Sub Task',
                l.value,
                A.AssignedTo,
                comments,
                null,
                null,
                NextActionDate,
                convert(varchar,isnull(A.percentageid,0)) + '% completed' ,
                DivID,'' as [Created By]
FROM Actions A
LEFT JOIN TaskReminder T ON A.TaskReminderID = T.TaskReminderID
LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC ON  T.EntityContactID = EC.entityContactID
LEFT JOIN Lookup L ON A.bittypeID = l.Lookupid
--LEFT JOIN (Select userid, firstname, surname from users) U on U.userid = CL.callcreatorid


UNION ALL

--Tickets
SELECT
                convert(varchar, T.TicketID) + '##Ticket'  as [key],  
                LogByID,
                Entityid, ProjectID,
                EntitycontactID,
                'Ticket',
                TicketType,
                U.UserID,
                tMessage,
                '',
                DateCaptured,
                DateCaptured,
                L.Value,
                DivID, u.firstname + ' ' + u.surname as [Created By]
FROM Tickets T
LEFT JOIN (SELECT  max(entitycontactid) as [EntitycontactID], TicketID FROM TicketContacts Group by Ticketid) TC
ON T.TicketID = TC.TicketID
LEFT JOIN (Select userid, firstname, surname from users) U on U.userid = T.logbyid
LEFT JOIN Lookup L ON L.LookupID = T.tStatus

UNION ALL

--Jobs
SELECT
                convert(varchar, P.ProjectID) + '##Job'  as [key] ,
                ProjectManagerID,
                Entityid, ProjectID,
                EntitycontactID,
                'Job',
                l.value,
                U.UserID,
                ProjectName,
                projectnotes,
                dateAdded,
                DateAdded,
                LS.Value,
                P.DivID, '' as [Created By]
FROM Projects P
Left JOIN lookup L ON P.ProjectTypeID = L.LookupID
LEFT JOIN (SELECT UserID, StaffID FROM Users) U ON P.TechnicianID = U.StaffID
LEFT JOIN Lookup LS ON P.projectstateid = LS.LookupID
LEFT JOIN (SELECT UserID, DefaultDivisionID FROM Users) UD ON P.ProjectManagerID = UD.UserID
--LEFT JOIN (Select userid, firstname, surname from users) U on U.userid = CL.callcreatorid
Where isnull(IsJob,0) = 1

)A
LEFT JOIN Lookup LD ON A.DivID = LD.LookupID
LEFT JOIN (SELECT UseriD, isnull(Firstname, '') + ' ' + isnull(surname,'') as [Assignee] From Users ) U ON A.AssignedTo = U.UserID


GO