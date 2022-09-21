SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_QLTimesheet_Data]
(
  @UserTimesheets nvarchar(max),
  @TimePeriodFrom datetime,
  @TimePeriodTo datetime,
  @RoleID AS INT,        
  @UserID AS INT
)

AS
--Created by :Mubin Saiyed
--Created date : 2022/09/13
--Last modified by : Mubin Saiyed
--Last modified : 2022/09/13 0
--Comments : Added New Filter StaffID and Start and End Date Wise

SET NOCOUNT ON
--Declare @@UserTimesheets nvarchar(max)='1,1,1;2022/03/21;2022/03/27,1,1,37;2022/03/21;2022/03/27'
select RTRIM(LTRIM(Item)) AS Item into #Staffs from [dbo].[SplitString](@UserTimesheets,',')
select 
Item,
SUBSTRING(Item,0, CHARINDEX(';',Item)) UserID,
SUBSTRING(SUBSTRING(Item,CHARINDEX(';',Item)+1,(len(Item)-(21+CHARINDEX(';',Item)+1))),0, CHARINDEX(';',SUBSTRING(Item,CHARINDEX(';',Item)+1,(len(Item)-(21+CHARINDEX(';',Item)+1))))) EntityID,
SUBSTRING(SUBSTRING(Item,CHARINDEX(';',Item)+1,(len(Item)-(21+CHARINDEX(';',Item)+1))),CHARINDEX(';',SUBSTRING(Item,CHARINDEX(';',Item)+1,(len(Item)-(21+CHARINDEX(';',Item)+1))))+1, LEN(SUBSTRING(Item,CHARINDEX(';',Item)+1,(len(Item)-(21+CHARINDEX(';',Item)+1))))) ProjectID,
cast(SUBSTRING(Item,(len(Item)-20), 10) as Date) FromDate,
cast(SUBSTRING(Item,len(Item)-9, 10) as Date) ToDate 
into #StaffDates
from  #Staffs


--Create a temp table for final select query:
IF OBJECT_ID('tempdb..#TSCalendar') IS NOT NULL
    DROP TABLE #TSCalendar

CREATE TABLE #TSCalendar
(
[TimesheetDate]  Datetime,
[TimesheetStatusID] int,
[TimesheetStatus] varchar(1000),
[OnlineAuthorize] varchar(5000),
[StaffID] int,
[UserID] int,
[UserName] varchar(1000),
[StaffImage] varchar(1000),
[EntityID] int,
[ClientName] varchar(1000),
[ProjectID] int,
[ProjectName] varchar(1000),
[ModuleID] int,
[ModuleName] varchar(1000),
[SiteManager] varchar(1000),
[Description] nvarchar(max),
[TotalHours] decimal(18,2),
[TravellingHours] decimal(18,2),
[OvertimeHours] decimal(18,2),
[StandardHours] decimal(18,2),
[WeekStartDate]  Datetime,
[WeekEndDate]  Datetime,
)

--Add Timesheets
INSERT INTO #TSCalendar (TimesheetDate, StaffID,UserID, UserName, StaffImage,EntityID,ClientName,ProjectID,ProjectName,ModuleID,ModuleName,SiteManager,Description, TotalHours,TravellingHours,OvertimeHours,
StandardHours,TimesheetStatus,TimesheetStatusID,OnlineAuthorize,WeekStartDate,WeekEndDate)
SELECT
Cast(T.TimesheetDate as date) as [Date],
U.StaffID as [StaffID],
U.UserID,
isnull(S.Firstname ,'') + ' ' + isnull(S.Surname,'') as [UserName],
S.StaffPicture as StaffImage,
e.EntityID,
e.Company as ClientName,
P.ProjectID,
P.ProjectName,
M.ModuleID,
M.ModuleName,
pm.Firstname + ' ' + pm.Surname as SiteManager,
dev.Notes as Description,
ISNULL(SUM(T.HoursDone),0) as [TotalHours],
(CASE WHEN MTRC.Value Like '%Travel%' THEN ISNULL(SUM(T.HoursDone),0) ELSE 0 END) as [TravellingHours],
CASE WHEN ISNULL(SUM(T.HoursDone),0) -  (CASE WHEN MTRC.Value Like '%Leave%' THEN ISNULL(SUM(T.HoursDone),0) ELSE 0 END) -
(CASE WHEN MTRC.Value Like '%Travel%' THEN ISNULL(SUM(T.HoursDone),0) ELSE 0 END)  >  ISNULL(LPD.HoursPerDay,8) AND
isnull(S.isContract,0) = 0 THEN ISNULL(SUM(T.HoursDone),0) - ISNULL(LPD.HoursPerDay,8) -
(CASE WHEN MTRC.Value Like '%Leave%' THEN ISNULL(SUM(T.HoursDone),0) ELSE 0 END) -
(CASE WHEN MTRC.Value Like '%Travel%' THEN ISNULL(SUM(T.HoursDone),0) ELSE 0 END)
ELSE
0
END  as [OvertimeHours],
ISNULL(SUM(T.HoursDone),0) -
(CASE WHEN MTRC.Value Like '%Leave%' THEN ISNULL(SUM(T.HoursDone),0) ELSE 0 END) -
(CASE WHEN MTRC.Value Like '%Travel%' THEN ISNULL(SUM(T.HoursDone),0) ELSE 0 END)
as [StandardHours],
lkp.Value as TimesheetStatus,
dev.DevApptStatus,
(select top 1 IPAddress + (CASE WHEN ec.FirstName IS NOT NULL THEN (' <br/> ' + (ISNULL(ec.FirstName,'') +' '+ISNULL(ec.Surname,''))) ELSE '' END) + ' <br/> ' + Convert(varchar,Date,120) from TimesheetStatusLog left join EntityContact ec on OnlineApprover = ec.EntityContactID where TimesheetID = T.DevApptID order by date desc) as OnlineAuthorize,
DATEADD(dd, -(DATEPART(dw, cast(Cast(T.TimesheetDate as date) as Date))-2), cast(Cast(T.TimesheetDate as date) as Date)) WeekStartDate,
DATEADD(dd, 8-(DATEPART(dw, cast(Cast(T.TimesheetDate as date) as Date))), cast(Cast(T.TimesheetDate as date) as Date)) WeekEndDate
FROM Timesheet T
join DevAppointment dev
on T.DevApptID = dev.DevApptID
join #StaffDates sd on T.DeveloperID=sd.UserID and T.EntityID=sd.EntityID and T.ProjectID=sd.ProjectID
and cast(TimesheetDate as Date)>=sd.FromDate and cast(TimesheetDate as Date)<=sd.ToDate
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON T.DeveloperID = U.UserID
LEFT JOIN (SELECT StaffID,StaffPicture, Firstname, Surname, IsActive,LeaveProfileID,isContract FROM Staff) S
ON U.StaffID = S.StaffID
LEFT JOIN (SELECT LeavedefaultID, HoursPerDay, WorkDays FROM LeaveProfileDetails) LPD
ON isnull(S.LeaveProfileID,0) = isnull(LPD.LeavedefaultID,0)
LEFT JOIN Entity e on T.EntityID = e.EntityID
LEFT JOIN (SELECT ProjectID, ProjectName,EntityID,ProjectManagerID FROM Projects) P
ON T.ProjectID = P.ProjectID
LEFT JOIN (SELECT ModuleID, ModuleName,TimesheetReportCatID FROM Modules) M
ON T.ModuleID = M.ModuleID
LEFT JOIN Staff pm on P.ProjectManagerID = pm.StaffID
LEFT JOIN Lookup MTRC
ON M.TimesheetReportCatID = MTRC.LookupID
LEFT join Lookup lkp
on dev.DevApptStatus = lkp.LookupID
WHERE T.TimesheetID is not null
and (@TimePeriodFrom is null or cast(TimesheetDate as Date)>=cast(@TimePeriodFrom as Date))
and (@TimePeriodTo is null or cast(TimesheetDate as Date)<=cast(@TimePeriodTo as Date))
--and (DevApptStatus!=@AuthDevStatus and DevApptStatus != @DecDevStatus)
GROUP BY U.StaffID,U.UserID, S.Firstname, S.Surname,S.StaffPicture,e.EntityID,e.Company,P.ProjectID, 
P.ProjectName,M.ModuleID, M.ModuleName,dev.Notes,MTRC.Value,dev.DevApptStatus,lkp.Value,T.DevApptID,LPD.HoursPerDay,
s.isContract, Cast(T.TimesheetDate as date),pm.Firstname,pm.Surname

Declare @StatusViewColumn Table        
(        
StatusID int,        
Color nvarchar(max)     
)        
        
insert into @StatusViewColumn        
select StatusID,StatusColor from StatusViewColumn        
where UserID=@UserID and ClassType='DevApptStatus' and isListStatus=1        
         
Declare @UserCount int=0        
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)        
if @UserCount = 0        
BEGIN        
insert into @StatusViewColumn        
select StatusID,StatusColor from StatusViewColumn         
where RoleID=@RoleID and ClassType='DevApptStatus' and isListStatus=1        
END 

SELECT iif(@TimePeriodFrom>WeekStartDate,@TimePeriodFrom,WeekStartDate) WeekStartDate,
	iif(@TimePeriodTo<WeekEndDate,@TimePeriodTo,WeekEndDate) WeekEndDate,[TimesheetDate],[StaffID],[UserID],[UserName],[StaffImage],ProjectID,ProjectName,ModuleID,ModuleName,Description,ClientName,[TotalHours], TravellingHours,OvertimeHours,StandardHours,EntityID,
TimesheetStatus,OnlineAuthorize,SiteManager,isnull(sc.Color,'#000000') StatusColor,TSC.TimesheetStatusID
FROM #TSCalendar TSC
left join @StatusViewColumn sc on TSC.TimesheetStatusID=sc.StatusID


DROP TABLE #TSCalendar

SET NOCOUNT OFF
GO