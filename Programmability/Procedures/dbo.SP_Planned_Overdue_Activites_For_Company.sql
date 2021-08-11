SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_Planned_Overdue_Activites_For_Company] 
(@EntityID int = null,
@EntityContactID int = null,
@UserID int,
@IsAdmin bit)
AS

/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2020-10-13
Last modified by  :     
Last modified     :     
Comments		  :     

***************************************************************************/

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
	[CreatedBy]
FROM 
(
--Actions
SELECT 
	convert(varchar, ActivityID) + '##Action' as [key] , 
	AddedByID as [CreatedBy], 
	A.LeadID, 
	A.EntityID,
	A.EntityContactID, 
	'Action' as [Type],
	L.Value as [SubType],
	A.UserID as [AssignedTo],
	Comments as [Description],
	ISNULL(LS.Value,'') + ' - ' + ISNULL(L.Value,'')  as [Subject], 
	DateAdded as [DateCreated], 
	A.DateNextAction as [Date],
	DivID, U.Firstname + ' ' + U.Surname as [Created By]
FROM Activity A
LEFT JOIN Lookup L ON A.ActivityTypeID = L.LookupID
LEFT JOIN Lookup LS ON A.ActionSectionID = LS.LookupID
LEFT JOIN Lookup LO ON A.ActivityOutcomeID = LO.LookupID
LEFT JOIN (Select userid, firstname, surname from users) U on U.userid = A.AddedByID
where ISNULL(A.isComplete,0) <> 1

UNION ALL

--Calls
SELECT 
	convert(varchar, CallLogID) + '##CallLog' as [key],
	CallCreatorID, 
	CL.LeadID, 
	(select EntityID from EntityContact where EntityContactID = CL.EntityContactID) as EntityID,
	CL.EntityContactID,
	'Call', 
	L.Value,
	CL.UserID, 
	CallDescription, 
	callsubject as [Subject],
	null, 
	ReminderDate, 
	DivID, U.firstname + ' ' + u.surname as [Created BY]
FROM CallLog CL
LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC ON  CL.EntityContactID = EC.entityContactID
LEFT JOIN Lookup L ON CL.CallTypeID = L.LookupID
LEFT JOIN Lookup LO ON CL.BusResID = LO.LookupID
LEFT JOIN (Select userid, firstname, surname from users) U on U.userid = CL.CreateByID
WHERE ISNULL(CL.isComplete,0) <> 1
UNION ALL

--Appointments
SELECT 
    convert(varchar, AppointmentID) + '##Appointment' as [key], 
    CreateUserID, 
    A.LeadID, 
	A.EntityID,
    apc.EntityContactID, 
    'Appointment',
    L.Value,
    A.ForUserID,
    A.notes, 
    Subject , 
    null, 
    [Date], 
    U.DefaultDivisionID, UN.firstname + ' ' + un.surname as [Created By]
FROM Appointment A
LEFT JOIN Lookup L ON A.ClientRelID = L.LookupID
LEFT JOIN (SELECT UserID, DefaultDivisionID FROM Users) U ON A.ForuserID = U.UserID
LEFT JOIN (Select top 1 Entitycontactid,apptid from appointmentcontacts) apc on apc.apptid = a.appointmentid
LEFT JOIN (Select userid, firstname, surname from users) UN on UN.userid = A.CreateUserID
WHERE ISNULL(A.Held,0) <> 1
UNION ALL

--Notes
SELECT 
    convert(varchar, AppointmentID) + '##Note' as [key], 
    N.createbyid, 
    N.NoteID, 
	N.EntityID,
    N.EntityContactID, 
    'Note',
    L.Value,
    N.createbyid,
    N.Description, 
    Subject , 
    null, 
    [Date], 
    UN.DefaultDivisionID, UN.firstname + ' ' + un.surname as [Created By]
FROM Notes N
LEFT JOIN Lookup L ON N.NoteTypeID = L.LookupID
LEFT JOIN (Select userid, firstname, surname,DefaultdivisionID from users) UN on UN.userid = N.createbyid
WHERE ISNULL(N.isComplete,0) <> 1
) A
LEFT JOIN Lookup LD ON A.DivID = LD.LookupID
LEFT JOIN (SELECT UserID, isnull(Firstname, '') + ' ' + isnull(surname,'') as [Assignee] From Users ) U ON A.AssignedTo = U.UserID
WHERE (@IsAdmin = 1 OR U.UserID = @UserID) 
AND (@EntityID IS NULL OR A.EntityID = @EntityID)
AND (@EntityContactID IS NULL OR A.EntityContactID = @EntityContactID)
ORDER BY  [NextDate]DESC
GO