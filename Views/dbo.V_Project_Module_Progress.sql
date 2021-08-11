SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
create View [dbo].[V_Project_Module_Progress] as

SELECT
	E.Company
	, E.AccountNum as [Account Number] 
	, P.ProjectName as [Project Name]
	, P.ProjectNum as [Project Code]
	, [Project Status] 
	, M.ModuleName as [Module Name]
	, M.Progress as [Module Progress]
	, M.StartDate as [Module Start Date]
	, M.EndDate as [Module End Date]
FROM Projects P
LEFT JOIN (
	SELECT ProjectID, ModuleName, Progress, StartDate, EndDate FROM Modules
) M ON M.ProjectID = P.ProjectID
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