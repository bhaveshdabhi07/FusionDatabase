SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_RPT_SubTask]
(
    @ProjectId INT,
    @ModuleId INT,
    @EntityId INT,
    @AssignedTo INT,
    @StartDate DATETIME,
    @EndDate DATETIME,
	@IsComplete BIT
)
AS
BEGIN
    SELECT 
        CLI.ClientActivityListItemID,
		CLI.Description AS SubTaskName,
		CLI.Comment,
		CASE 
		WHEN ISNULL(CLI.IsComplete, 0) = 0 THEN 'In Progress'
		ELSE 'Complete'END AS Status,
		CLI.DateModified,
		CLI.CompletedDate,
		CLI.IsComplete,
        E.Company as EntityName,
        P.ProjectName,
        md.ModuleName,
        ISNULL(U.FirstName, '') + IIF(ISNULL(U.Surname, '') <> '', ' ' + U.Surname, '') AS AssignedToName,
        CLI.DueDate
    FROM ClientActivityList CL
    INNER JOIN ClientActivityListItem CLI ON CLI.ClientActivityListID = CL.ClientActivityListID
    INNER JOIN Projects P ON P.ProjectID = CL.ProjectID
    LEFT JOIN Entity E ON E.EntityID = P.EntityID
    INNER JOIN Modules md ON CLI.ModuleID = md.ModuleID
    LEFT JOIN Users U ON U.UserID = CLI.AssignedTo
    WHERE 
        (@ProjectId is null OR CL.ProjectID = @ProjectId) AND
        (@ModuleId  is null OR CLI.ModuleID = @ModuleId) AND
        (@EntityId  is null OR P.EntityID = @EntityId) AND
        (@AssignedTo  is null OR CLI.AssignedTo = @AssignedTo) AND
		(@StartDate IS NULL OR CAST(CLI.DueDate as DATE) >= CAST(@StartDate as DATE)) AND
		(@EndDate IS NULL OR CAST(CLI.DueDate as DATE) <= CAST(@EndDate as DATE)) AND
		(ISNULL(@IsComplete,0)=0 OR CLI.IsComplete=@IsComplete)
END
GO