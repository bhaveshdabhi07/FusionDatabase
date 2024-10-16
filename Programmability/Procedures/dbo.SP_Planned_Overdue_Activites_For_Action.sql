SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_Planned_Overdue_Activites_For_Action] (@ActionID bigint,@UserID bigint,@IsAdmin bit)
AS

/***************************************************************************
Created by        :     
Created date      :     
Last modified by  :     dylan
Last modified     :     2024/10/16
Comments		  :     made sql actually compile

***************************************************************************/

DECLARE @DateNow as DateTime
SET @DateNow = GETDATE()

SELECT distinct
	[Key],
	LD.Value as [Division], 
	A.EntityID,
	A.EntityContactID,
	Type, 
	SubType, 
	[Description], 
	Subject,
	Case when A.AssignedTo < 0 then convert(varchar,abs(A.AssignedTo)) + ' Assignees' ELSE U.Assignee END as [Assignee],
	convert(varchar,[Date],111) + ' ' + convert(varchar,[Date],108) as [NextDate],
	[CreatedBy], 
	[Status],
	A.ActionID
FROM 
(
--Calls
SELECT 
	convert(varchar, CallLogID) + '##CallLog' as [key],
	CallCreatorID as [CreatedBy], 
	CL.LeadID, 
	(select EntityID from EntityContact where EntityContactID = CL.EntityContactID) as EntityID,
	CL.EntityContactID,
	'Call' as [Type],
	L.Value as [SubType],
	CL.UserID as [AssignedTo], 
	CallDescription as [Description], 
	callsubject as [Subject],
	null as [DateCreated], 
	ReminderDate as [Date], 
	CL.DivID, U.firstname + ' ' + u.surname as [Created BY], CL.AssessmentID,
	CL.ActionID,
	CASE WHEN ReminderDate > @DateNow THEN 'Planned' WHEN @DateNow > ReminderDate THEN 'Overdue' ELSE '' END AS [Status]
FROM CallLog CL
LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC ON  CL.EntityContactID = EC.entityContactID
LEFT JOIN Lookup L ON CL.CallTypeID = L.LookupID
LEFT JOIN Lookup LO ON CL.BusResID = LO.LookupID
LEFT JOIN (Select userid, firstname, surname from users) U on U.userid = CL.CreateByID
LEFT JOIN Activity Act ON Act.ActivityID = CL.ActionID
WHERE ISNULL(CL.isComplete,0) <> 1

UNION ALL

--Appointments
SELECT 
    convert(varchar, AppointmentID) + '##Appointment' as [key], 
    CreateUserID, 
    A.LeadID, 
	A.EntryID,
    apc.EntityContactID, 
    'Appointment',
    L.Value,
    A.ForUserID,
    A.notes, 
    A.Subject , 
    null, 
    [Date], 
    U.DefaultDivisionID, UN.firstname + ' ' + un.surname as [Created By], A.AssessmentID,
	A.ActivityID as ActionID,
	CASE WHEN [Date] > @DateNow THEN 'Planned' WHEN @DateNow > [Date] THEN 'Overdue' ELSE '' END AS [Status]
FROM Appointment A
LEFT JOIN Lookup L ON A.ClientRelID = L.LookupID
LEFT JOIN (SELECT UserID, DefaultDivisionID FROM Users) U ON A.ForuserID = U.UserID
LEFT JOIN (Select top 1 Entitycontactid,apptid from appointmentcontacts) apc on apc.apptid = a.appointmentid
LEFT JOIN (Select userid, firstname, surname from users) UN on UN.userid = A.CreateUserID
LEFT JOIN Activity Act ON Act.ActivityID = A.ActivityID
WHERE ISNULL(A.Held,0) <> 1
) A
LEFT JOIN Lookup LD ON A.DivID = LD.LookupID
LEFT JOIN (SELECT UserID, isnull(Firstname, '') + ' ' + isnull(surname,'') as [Assignee] From Users ) U ON A.AssignedTo = U.UserID
WHERE (@IsAdmin = 1 OR U.UserID = @UserID) 
AND A.Status <> '' AND (A.ActionID = @ActionID)
ORDER BY  [NextDate]DESC
GO