SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_FORCAST_REPORT]( @ProjectIDs nvarchar(max),@StartDate datetime,@EndDate datetime)
AS
select ProjectID,ProjectName,IsInActive,DateStart,DateEnd,HoursSpent from Projects 
where CharIndex(',' + convert(varchar,ProjectID ) +',' ,  ',' + @ProjectIDs + ',') > 0

select m.ModuleID,m.ProjectID,m.ModuleName,m.DueDate,m.Status,lk.Value as StatusName,m.StartDate,m.EndDate,m.EstHours from Modules m
left join lookup lk
on m.status= lk.LookupID where CharIndex(',' + convert(varchar,m.ProjectID ) +',' ,  ',' + @ProjectIDs + ',') > 0

select ModuleID,StartDate,EndDate,Hours as WeekHours from ModuleWeekHours
where ModuleID in (select ModuleID from Modules where CharIndex(',' + convert(varchar,ProjectID ) +',' ,  ',' + @ProjectIDs + ',') > 0)
AND StartDate >= @StartDate AND StartDate < @EndDate 

select HoursDone as Hours,TimesheetDate as Date,ModuleID from Timesheet
where ModuleID in (select ModuleID from Modules where CharIndex(',' + convert(varchar,ProjectID ) +',' ,  ',' + @ProjectIDs + ',') > 0)
AND TimesheetDate >= @StartDate AND TimesheetDate < @EndDate
GO