SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_Projects_By_Workcodes]
(
	@ModuleIDs varchar(max)
)
as
Begin
	Select  P.ProjectName,M.ModuleName,SUM(isnull(HoursDone,0)) as Hours From  Modules M 
	left join Timesheet T
	ON T.ModuleID = M.ModuleID
	left Join Projects P
	ON M.ProjectID = P.ProjectID
	Where (@ModuleIDs IS NULL OR CharIndex(',' + convert(varchar,M.ModuleID) +',' ,  ',' + @ModuleIDs + ',') > 0)
	Group By M.ModuleName, P.ProjectName
End
GO