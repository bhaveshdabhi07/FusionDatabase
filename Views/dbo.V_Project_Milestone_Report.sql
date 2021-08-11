SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create View [dbo].[V_Project_Milestone_Report] as

SELECT
	E.Company
	, P.ProjectName as [Project Name]
	, P.ProjectNum as [Project Code]
	--, [Project Status] 
	, M.ModuleName as [Module Name]
	,CAL.[Description] as [Task]
	,CONVERT(VARCHAR,DateDue, 111) AS [Date Due]
	,CASE WHEN CAL.IsComplete = 1 THEN 'Yes' ELSE 'No' END as [Completed]
	--, M.Progress as [Module Progress]
	--, M.StartDate as [Module Start Date]
	--, M.EndDate as [Module End Date]
FROM Projects P
LEFT JOIN (
	SELECT ProjectID, ModuleName, Progress, StartDate, EndDate FROM Modules
) M ON M.ProjectID = P.ProjectID
LEFT JOIN (
	SELECT CAI.ModuleID, [Description], IsMilestone, IsComplete,DateDue FROM ClientActivityListItem CAI
	LEFT JOIN ClientActivityList CAL ON CAL.ClientActivityListID = CAI.ClientActivityListID
) CAL ON M.ProjectID = P.ProjectID
LEFT JOIN (
	select 
	ProjectStateID
	,ProjectState as [Project Status]
	from projectstate
) PS ON PS.ProjectStateID = P.projectstateid
LEFT JOIN (
	SELECT EntityID, Company, AccountNum FROM Entity
) E ON E.EntityID = P.EntityID
GO