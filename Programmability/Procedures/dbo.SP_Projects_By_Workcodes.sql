SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_Projects_By_Workcodes]
(
	@StartDate datetime,
	@EndDate datetime,
	@ModuleIDs varchar(max),
	@UserID nvarchar(max) = null
)
as
Begin
	Select  P.ProjectName,M.ModuleName,SUM(isnull(HoursDone,0)) as Hours From  Modules M 
	left join Timesheet T
	ON T.ModuleID = M.ModuleID
	left Join Projects P
	ON M.ProjectID = P.ProjectID
	left join ModuleAssignees mass
	on m.ModuleID = mass.ModuleID
	left join Users usr
	on mass.StaffID = usr.StaffID
	Where CAST(T.TimesheetDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
	AND (@ModuleIDs IS NULL OR CharIndex(',' + convert(varchar,M.ModuleID) +',' ,  ',' + @ModuleIDs + ',') > 0)
	AND (@UserID IS NULL OR CharIndex(',' + convert(varchar,usr.UserID) +',' ,  ',' + @UserID + ',') > 0)
	Group By M.ModuleName, P.ProjectName
End
GO