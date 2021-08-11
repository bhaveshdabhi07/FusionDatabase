SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_COMPANY_ACTIVITY_REPORT_TOTAL]
AS
	SELECT * FROM 
	(
	SELECT ACT.EntityID, ACT.ActivityID as ID FROM dbo.Activity ACT where ACT.EntityID is not null
	UNION ALL             
	SELECT EC.EntityID, C.CallLogID as ID  FROM dbo.CallLog C
	JOIN dbo.EntityContact EC on C.EntityContactID = EC.EntityContactID where C.EntityContactID is not null
	UNION ALL             
	SELECT APP.EntityID, APP.AppointmentID as ID  FROM dbo.Appointment APP where App.EntityID is not null
	UNION ALL             
	SELECT ECC.EntityID, TR.TaskReminderID as ID  FROM dbo.TaskReminder TR 
	JOIN dbo.EntityContact ECC on TR.EntityContactID = ECC.EntityContactID where TR.EntityContactID is not null
	UNION ALL       
	SELECT TK.EntityID,TK.ticketID as ID  FROM dbo.Tickets TK where TK.EntityID is not null
	UNION ALL             
	SELECT N.EntityID,N.NoteID as ID  FROM dbo.Notes N where N.EntityID is not null
	UNION ALL
	SELECT P.EntityID,P.ProjectID as ID  FROM dbo.Projects AS P WHERE (ISNULL(P.isJob, 0) = 1) AND P.EntityID is not null
	UNION ALL
	SELECT OP.entityID as EntityID, OP.OpportunityID as ID FROM dbo.Opportunities OP where OP.EntityID is not null)S
GO