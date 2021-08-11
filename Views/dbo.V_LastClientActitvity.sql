SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_LastClientActitvity]
AS

	SELECT NEWID() as [vID], EntityID, 'Action: ' + isnull(Comments,'') as [Comments], [DateAdded]  FROM Activity 
	WHERE ActivityID in (SELECT max(ActivityID) FROM Activity Group by EntityID)
	UNION ALL
	SELECT NEWID() as [vID], EntityID, 'Note: ' + isnull(Notes,[Description]), [Date] FROM Notes 
	WHERE NoteID in (SELECT Max(NoteID) FROM Notes Group By EntityID)
	UNION ALL
	SELECT NEWID() as [vID], EC.EntityID, 'Call: ' + isnull(CallDescription,''),[CallDate] FROM CallLog CL LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC ON CL.EntityContactID = EC.EntityContactID 
	WHERE CalllogID in (SELECT Max(CallLogID) FROM CallLog CL LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC ON CL.EntityContactID = EC.EntityContactID Group By EC.EntityID)
	UNION ALL
	SELECT NEWID() as [vID], EntityID, 'Appointment: ' + isnull(Subject,''), [Date] FROM Appointment 
	where AppointmentID in (SELECT Max(appointmentID) From Appointment Group by EntityID)
	--ORDER by EntityID, DateAdded

GO