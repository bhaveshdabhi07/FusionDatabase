SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_FORCAST_REPORT]( @ProjectIDs nvarchar(max),@StartDate datetime,@EndDate datetime)
AS
select ProjectID,ProjectName,IsInActive,DateStart,DateEnd,HoursSpent,Cast(10 as float) PaidHours,Cast(20 as float) NotPaidHours from Projects 
where CharIndex(',' + convert(varchar,ProjectID ) +',' ,  ',' + @ProjectIDs + ',') > 0

select m.ModuleID,m.ProjectID,m.ModuleName,m.DueDate,m.Status,lk.Value as StatusName,m.StartDate,m.EndDate,m.EstHours,
Cast(10 as float) PaidHours,Cast(20 as float) NotPaidHours from Modules m
left join lookup lk
on m.status= lk.LookupID where CharIndex(',' + convert(varchar,m.ProjectID ) +',' ,  ',' + @ProjectIDs + ',') > 0

select ModuleID,StartDate,EndDate,Hours as WeekHours from ModuleWeekHours
where ModuleID in (select ModuleID from Modules where CharIndex(',' + convert(varchar,ProjectID ) +',' ,  ',' + @ProjectIDs + ',') > 0)
AND StartDate >= @StartDate AND StartDate < @EndDate 

select HoursDone as Hours,TimesheetDate as Date,ModuleID from Timesheet
where ModuleID in (select ModuleID from Modules where CharIndex(',' + convert(varchar,ProjectID ) +',' ,  ',' + @ProjectIDs + ',') > 0)
AND TimesheetDate >= @StartDate AND TimesheetDate < @EndDate 

select t.ProjectID,t.ModuleID,TimesheetDate as Date,t.HoursDone as Hours from Timesheet t
join DevAppointment d  on d.DevApptID=t.DevApptID
join (select * from ClientUserConfig where Type='TimesheetPaidStatus') cu on t.DeveloperID=cu.UserID and d.DevApptStatus=cu.LookupID
where  t.ModuleID in (select ModuleID from Modules where CharIndex(',' + convert(varchar,t.ProjectID ) +',' ,  ',' + @ProjectIDs + ',') > 0)
AND t.TimesheetDate >= @StartDate AND t.TimesheetDate < @EndDate 

select t.ProjectID,t.ModuleID,TimesheetDate as Date,t.HoursDone as Hours from Timesheet t
join DevAppointment d  on d.DevApptID=t.DevApptID
join (select * from ClientUserConfig where Type='TimesheetNotPaidStatus') cu on t.DeveloperID=cu.UserID and d.DevApptStatus=cu.LookupID
where  t.ModuleID in (select ModuleID from Modules where CharIndex(',' + convert(varchar,t.ProjectID ) +',' ,  ',' + @ProjectIDs + ',') > 0)
AND t.TimesheetDate >= @StartDate AND t.TimesheetDate < @EndDate 



GO