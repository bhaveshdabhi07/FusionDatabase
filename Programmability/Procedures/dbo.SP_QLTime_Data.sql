SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_QLTime_Data]
(
@FirstDate Datetime=null,
@LastDate Datetime=null,
@Status1 varchar(500)=null,
@Status2 varchar(500)=null,
@AuthoriseStatus varchar(500)=null,
@TimesheetIDs nvarchar(max) = null,
@StaffIDs nvarchar(max) = null,
@ProjectID int = null,
@EntityID int = null
)

AS
--Created by : Bhavesh Dabhi
--Created date : 2020/04/01 09:30
--Last modified by : Bhavesh Dabhi
--Last modified : 2021/06/17
--Comments : Added Client Name and Site manager in list

SET NOCOUNT ON


--Create a temp table for final select query:
IF OBJECT_ID('tempdb..#TSCalendar') IS NOT NULL
    DROP TABLE #TSCalendar

CREATE TABLE #TSCalendar
(
[TimesheetDate]  Datetime,
TimesheetStatus varchar(1000),
OnlineAuthorize varchar(5000),
[StaffID] int,
[UserName] varchar(1000),
[StaffImage] varchar(1000),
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
[StandardHours] decimal(18,2)
)

--Add Timesheets
INSERT INTO #TSCalendar (TimesheetDate, StaffID, UserName, StaffImage,ClientName,ProjectID,ProjectName,ModuleID,ModuleName,SiteManager,Description, TotalHours,TravellingHours,OvertimeHours,
StandardHours,TimesheetStatus,OnlineAuthorize)
SELECT
Cast(T.TimesheetDate as date) as [Date],
U.StaffID as [StaffID] ,
isnull(S.Firstname ,'') + ' ' + isnull(S.Surname,'') as [UserName],
S.StaffPicture as StaffImage,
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
(select top 1 IPAddress + (CASE WHEN ec.FirstName IS NOT NULL THEN (' <br/> ' + (ISNULL(ec.FirstName,'') +' '+ISNULL(ec.Surname,''))) ELSE '' END) + ' <br/> ' + Convert(varchar,Date,120) from TimesheetStatusLog left join EntityContact ec on OnlineApprover = ec.EntityContactID where TimesheetID = T.DevApptID order by date desc) as OnlineAuthorize
FROM Timesheet T
join DevAppointment dev
on T.DevApptID = dev.DevApptID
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
AND CAST(TimesheetDate as date) >= CAST(@FirstDate as date) AND  Cast(TimesheetDate as date) <= Cast(@LastDate as date)
AND (@Status1 IS NULL OR @Status1 != ISNULL(lkp.Value,''))
AND (@Status2 IS NULL OR @Status2 != ISNULL(lkp.Value,''))
AND (@AuthoriseStatus IS NULL OR @AuthoriseStatus = ISNULL(lkp.Value,'') OR 'Authorised' = ISNULL(lkp.Value,''))
AND (@TimesheetIDs IS NULL OR CharIndex(',' + convert(varchar,T.TimesheetID) +',' ,  ',' + @TimesheetIDs + ',') > 0)
AND (@StaffIDs IS NULL OR CharIndex(',' + convert(varchar,U.StaffID) +',' ,  ',' + @StaffIDs + ',') > 0)
AND (@ProjectID IS NULL OR T.ProjectID = @ProjectID)
AND (@EntityID IS NULL OR P.EntityID = @EntityID)
GROUP BY U.StaffID, S.Firstname, S.Surname,S.StaffPicture,e.Company,P.ProjectID, P.ProjectName,M.ModuleID, M.ModuleName,dev.Notes,MTRC.Value,lkp.Value,T.DevApptID,LPD.HoursPerDay,s.isContract, Cast(T.TimesheetDate as date),pm.Firstname,pm.Surname

SELECT [TimesheetDate],[StaffID],[UserName],[StaffImage],ProjectID,ProjectName,ModuleID,ModuleName,Description,ClientName,[TotalHours], TravellingHours,OvertimeHours,StandardHours,
TimesheetStatus,OnlineAuthorize,SiteManager
FROM #TSCalendar TSC


DROP TABLE #TSCalendar

SET NOCOUNT OFF

GO