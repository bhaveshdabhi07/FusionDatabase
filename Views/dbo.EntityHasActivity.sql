SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE VIEW [dbo].[EntityHasActivity]
AS
SELECT 
A.ID,
A.EntityID,
A.UserID,
A.EntityContactID
from 
(SELECT A.CallLogID as ID,ec.EntityID,ec.EntityContactID,A.UserID
FROM CallLog A
JOIN EntityContact ec on A.EntityContactID = ec.EntityContactID
WHERE ISNULL(A.isComplete,0) = 0 

UNION ALL
SELECT A.AppointmentID as ID,A.EntityID, ac.EntityContactID,A.ForUserID as UserID
FROM Appointment A
left join AppointmentContacts ac on A.AppointmentID = ac.apptID
WHERE  ISNULL(A.Held,0) = 0

UNION ALL
SELECT A.ActivityID as ID,A.EntityID, A.EntityContactID,A.UserID
FROM Activity A
WHERE  ISNULL(A.isComplete,0) = 0

UNION ALL
SELECT N.NoteID as ID,N.EntityID, N.EntityContactID,N.createbyid as UserID
FROM Notes N
WHERE ISNULL(N.isComplete,0) = 0
)A
GO