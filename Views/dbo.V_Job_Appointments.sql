SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_Job_Appointments]
AS
SELECT AppointmentID, [Assigned To] as "AssignedTo", Company, ProjectID, EC.Contact,
Convert(Varchar,[Date], 101) + ' ' + convert(Varchar,[Date], 108) as [Start],
Convert(Varchar,[EndDate], 101) + ' ' + convert(Varchar,[EndDate], 108) as [End],
Subject, Notes
FROM Appointment A
LEFT JOIN (SELECT EntityID, Company FROM Entity) E
ON A.Entityid = E.Entityid
LEFT JOIN (SELECT EntityContactID, isnull(firstname,'') + ' ' + isnull(Surname,'')  as [Contact] FROM Entitycontact) EC
ON A.EntityContactID = EC.Entitycontactid
LEFT JOIN (SELECT userID,isnull(firstname,'') + ' ' + isnull(Surname,'')  as [Assigned To] From Users ) U
ON A.ForUserID = U.UserID
GO