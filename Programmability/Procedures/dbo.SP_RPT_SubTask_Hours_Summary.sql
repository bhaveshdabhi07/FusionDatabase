SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create Procedure [dbo].[SP_RPT_SubTask_Hours_Summary]
(
    @ProjectID nvarchar(4000),
    @ModuleID nvarchar(4000),
	@StartDate datetime,
	@EndDate datetime
)
AS
BEGIN
	select prj.ProjectID,prj.ProjectName,md.ModuleID,md.ModuleName,ca.ClientActivityListID,ca.GeneralDescription TaskName,
	cai.ClientActivityListItemID,cai.Description SubTaskName,Sum(tm.HoursDone) HoursDone from Timesheet tm
	join DevAppointment dv on tm.DevApptID=dv.DevApptID
	join Projects prj on tm.ProjectID=prj.ProjectID
	join Modules md on tm.ModuleID=md.ModuleID
	join ClientActivityList ca on dv.ClientActivityListID=ca.ClientActivityListID
	join ClientActivityListItem cai on dv.ClientActivityListItemID=cai.ClientActivityListItemID
	Where dv.Date between @StartDate and dateadd(day,1,@EndDate)
	AND (@ProjectID = '0' OR  CharIndex( ',' + convert(varchar,dv.ProjectID) +',' ,  ',' + @ProjectID + ',') > 0)
	AND (@ModuleID = '0' OR  CharIndex( ',' + convert(varchar,dv.ModuleID) +',' ,  ',' + @ModuleID + ',') > 0)
	Group By prj.ProjectID,prj.ProjectName,md.ModuleID,md.ModuleName,ca.ClientActivityListID,ca.GeneralDescription,
	cai.ClientActivityListItemID,cai.Description
END

GO