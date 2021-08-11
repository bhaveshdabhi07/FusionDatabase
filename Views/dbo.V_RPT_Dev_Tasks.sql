SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE VIEW [dbo].[V_RPT_Dev_Tasks]
AS
	SELECT 
		E.Company,
		P.ProjectName as [Project],
		CAL.GeneralDescription as [Description],
		PR.PriorityType as [Priority],
		LS.Value as [Status],
		CASE WHEN ISNULL(CAL.isCompleted,0) = 0 THEN 'No' ELSE 'Yes' END as [Completed] ,
		CASE WHEN ISNULL(CAL.isApproved,0) = 0 THEN 'No' ELSE 'Yes' END as [Approved],
		ISNULL(UO.FirstName, '') + ' ' + ISNULL(UO.Surname, '') as [Owner],
		ISNULL(U.FirstName, '') + ' ' + ISNULL(U.Surname, '') as [Assigned To],
		Convert(varchar,DateIssued,111) + ' ' + Convert(varchar,DateIssued,108) as [Date Issued],
		Convert(varchar,DateDue,111) + ' ' + Convert(varchar,DateDue,108) as [Due Date],
		Convert(varchar,DateFollowUp,111) + ' ' + Convert(varchar,DateFollowUp,108) as [Follow-Up Date],
		Escalation,
		SUM(ISNULL(CALI.EstimatedHours,0)) as [Est. Hours],
		(isnull(cast(compActCount as float),0) / isnull(cast(ActCount as float),1) ) * 100 as [Progress],
		M.ModuleName AS [Module Name],
		CAL.GeneralDescription AS [Sub Type Description],
		CALI.FName AS [SubTask]
	    FROM ClientActivityList CAL WITH(NOLOCK)
	LEFT JOIN ClientActivityListItem CALI WITH(NOLOCK) ON CAL.ClientActivityListID = CALI.ClientActivityListID
	LEFT JOIN Projects P WITH(NOLOCK) ON P.ProjectID = CAL.ProjectID
	LEFT JOIN Entity E WITH(NOLOCK) ON E.EntityID = P.EntityID 
	LEFT JOIN Users U WITH(NOLOCK) ON U.UserID = CALI.AssignedTo
	LEFT JOIN Users UO WITH(NOLOCK) ON UO.UserID = CAL.OwnerID
	LEFT JOIN Priority PR WITH(NOLOCK) ON CAL.PriorityID = PR.PriorityID
	LEFT JOIN (SELECT ModuleID, ProjectID, ModuleName FROM Modules) M ON M.ProjectID = CAL.ProjectID
	LEFT JOIN Lookup LS WITH(NOLOCK) ON LS.LookupID = CAL.StatusID
	LEFT JOIN (SELECT count(ClientActivityListItemID) as [CompActCount],ClientActivityListID FROM ClientActivityListItem WITH(NOLOCK) WHERE isnull(IsComplete,0) = 1 Group by ClientActivityListID) CACC
			ON CAL.ClientActivityListID = CACC.ClientActivityListID
	LEFT JOIN (SELECT count(ClientActivityListItemID) as [ActCount],ClientActivityListID FROM ClientActivityListItem WITH(NOLOCK) Group by ClientActivityListID) CAC
			ON CAL.ClientActivityListID = CAC.ClientActivityListID
	WHERE ((isnull(cast(compActCount as float),0) / isnull(cast(ActCount as float),1) ) * 100 <> 100) 
		AND CAL.DateIssued > DATEADD(YEAR, -3, GETDATE())
	GROUP BY E.Company, P.ProjectName, CAL.GeneralDescription, PR.PriorityType, LS.Value, CAL.isCompleted, CAL.IsApproved, UO.FirstName, UO.Surname,
		U.FirstName, U.Surname, CAL.DateIssued, CAL.DateDue, CAL.DateFollowUp, CAL.Escalation, CACC.compActCount, CAC.ActCount, M.ModuleName, CALI.FName

GO