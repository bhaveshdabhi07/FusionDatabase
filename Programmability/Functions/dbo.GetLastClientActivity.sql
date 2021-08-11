SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[GetLastClientActivity](@EntityID INT) 
	RETURNS VARCHAR(8000)
AS
BEGIN

	RETURN (
	SELECT TOP 1 Comments FROM (

	SELECT EntityID, 'Action: ' + isnull(Comments,'') as [Comments], [DateAdded]  FROM Activity 
	WHERE ActivityID in (SELECT max(ActivityID) FROM Activity Group by EntityID)
	AND EntityID = @EntityID
	UNION ALL
	SELECT EntityID, 'Note: ' + isnull(Notes,[Description]), [Date] FROM Notes 
	WHERE NoteID in (SELECT Max(NoteID) FROM Notes Group By EntityID)
	AND EntityID = @EntityID
	UNION ALL
	SELECT EC.EntityID, 'Call: ' + isnull(CallDescription,''),[CallDate] FROM CallLog CL LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC ON CL.EntityContactID = EC.EntityContactID 
	WHERE CalllogID in (SELECT Max(CallLogID) FROM CallLog CL LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC ON CL.EntityContactID = EC.EntityContactID Group By EC.EntityID)
	AND EntityID = @EntityID
	UNION ALL
	SELECT EntityID, 'Appointment: ' + isnull(Subject,''), [Date] FROM Appointment 
	where AppointmentID in (SELECT Max(appointmentID) From Appointment Group by EntityID)
	AND EntityID = @EntityID
	) Z
	ORDER by DateAdded DESC)
END
GO