SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE procedure [dbo].[SP_TimesheetCalendar]
(
@FirstDate Datetime=null,
@LastDate Datetime=null,
@BusinessUnitID nvarchar(max)=null,
@Staff nvarchar(max) = null,
@isAdmin bit,
@isApprover bit=null,
@RestrictView bit=null,
@UserID int=null,
@StaffID int=null,
@ISReport bit=null
)

AS
--Re-Created by		:	Hal Fynn
--Re-Created date	:	2019/08/29 16:05
--Last modified by	:	Bhavesh Dabhi
--Last modified		:	2020/06/23 12:03

/*
DECLARE @FirstDate as Datetime='2019/01/21'
DECLARE @LastDate as Datetime= '2019/11/17'
DECLARE @BusinessUnitID as int = 0
DECLARE @Staff as varchar(200) =''
DECLARE @isAdmin as bit = 1
DECLARE @isApprover  as bit = 0
DECLARE @RestrictView as bit =0
DECLARE @UserID as int = 1
DECLARE @StaffID as int = 1
*/
SET NOCOUNT ON 
 

--Create a temp table for list of all days in range:
IF OBJECT_ID('tempdb..#TSCalDay') IS NOT NULL
    DROP TABLE #TSCalDay

CREATE TABLE #TSCalDay
(
CalDay Date
)

DECLARE @CalDay as date
SET @CalDay = @FirstDate
WHILE @CalDay <= @LastDate
BEGIN
	INSERT INTO #TSCalDay (CalDay) 
	SELECT @CalDay

	SET @CalDay = dateadd(day,1,@CalDay)
END


--Create a temp table for filtering the list of users:
IF OBJECT_ID('tempdb..#TSUsers') IS NOT NULL
    DROP TABLE #TSUsers

CREATE TABLE #TSUsers
(
UserID int,
StaffID int,
UserName varchar(1000),
CountryID int,
BusinessUnitID int
)

INSERT INTO #TSUsers (UserID, StaffID, UserName, CountryID, BusinessUnitID )
SELECT distinct  U.UserID , S.StaffID,  isnull(S.Firstname,'') + ' ' + isnull(S.Surname,''), LPD.CountryID  ,S.JobDepartment
FROM Users U
LEFT JOIN (SELECT StaffID, ISActive, Firstname, Surname, LeaveProfileID , JobDepartment   FROM Staff) S
	ON U.StaffID = S.StaffID
LEFT JOIN (SELECT * FROM LeaveProfileDetails ) LPD
	ON S.LeaveProfileID = LPD.LeavedefaultID 
LEFT JOIN (SELECT  isnull(DeveloperID,0) as [UserID], ProjectID FROM Timesheet WHERE CAST([TimesheetDate] as date) BETWEEN CAST(@FirstDate as date) AND CAST(@LastDate as DATE)) TS
	ON  U.UserID = TS.UserID
LEFT JOIN (SELECT * FROM OnlineTimesheetApproval WHERE ForUserID = @UserID) OTA
	ON U.UserID = OTA.UserId
LEFT JOIN (SELECT * FROM ProjectManagers WHERE StaffID = @StaffID  ) PM
	ON TS.ProjectID = PM.ProjectID 
WHERE 
(isnull(S.IsActive ,1)  = 1 OR TS.USerID is not null)
AND
(
	(U.UserID = @UserID )
OR
	(@IsAdmin = 1 )
OR
	(@IsApprover = 1 AND OTA.ForuserID is not null)
OR 
	(@RestrictView = 1 AND PM.StaffID is not null )
)
AND (@Staff IS NULL OR CharIndex(','+convert(varchar,S.StaffID)+',',','+@Staff+',')>0)
AND (@BusinessUnitID IS NULL OR CharIndex(','+convert(varchar,S.JobDepartment)+',',','+@BusinessUnitID+',')>0)


--Create a temp table for final select query:
IF OBJECT_ID('tempdb..#TSCalendar') IS NOT NULL
    DROP TABLE #TSCalendar

CREATE TABLE #TSCalendar
(
[Date]  Datetime,
[DeveloperID] int,
[UserName] varchar(1000),
[EmployeeNo] varchar(1000),
[StaffPic] varchar(1000),
[ProjectID] int,
[ProjectName] varchar(1000),
[Comments] varchar(8000),
[TimeSheetType] int,
[TotalHours] decimal(18,2),
[TravellingHours] decimal(18,2),
[OvertimeHours] decimal(18,2)
)

IF(@ISReport = 0)
BEGIN
	INSERT INTO #TSCalendar ([Date], DeveloperID, Username)
	SELECT C.Calday, T.UserID, T.UserName 
	FROM #TSCalDay  C
	CROSS JOIN #TSUsers  T
END
ELSE 
BEGIN
	INSERT INTO #TSCalendar ([Date])
	SELECT C.Calday 
	FROM #TSCalDay  C
END
 
 
--Add Timesheets
INSERT INTO #TSCalendar (Date, DeveloperID, UserName,EmployeeNo,StaffPic, Comments,ProjectID,ProjectName, TimeSheetType, TotalHours,TravellingHours,OvertimeHours )
SELECT 
Cast(T.TimesheetDate as date) as [Date],
U.UserID as [DeveloperID] ,
isnull(S.Firstname ,'') + ' ' + isnull(S.Surname,'') as [UserName],
s.StaffNum,
S.StaffPicture,
'Project: ' + isnull(P.ProjectName,'') + char(13)
+ 'Module: ' + isnull(M.ModuleName,'') + char(13)
+ 'Billing Status: ' + 	 isnull(BS.[Value] ,'') + char(13)
as [Comments],
P.ProjectID,
P.ProjectName,
CASE WHEN  TLI.ModuleID is not null THEN 2 ELSE 1 END as [TimesheetType],
ISNULL(SUM(T.HoursDone),0) as [TotalHours],
(CASE WHEN MTRC.Value Like '%Travel%' THEN ISNULL(SUM(T.HoursDone),0) ELSE 0 END) as [TravellingHours],
CASE WHEN ISNULL(SUM(T.HoursDone),0) -  (CASE WHEN MTRC.Value Like '%Leave%' THEN ISNULL(SUM(T.HoursDone),0) ELSE 0 END) -
(CASE WHEN MTRC.Value Like '%Travel%' THEN ISNULL(SUM(T.HoursDone),0) ELSE 0 END)  >  ISNULL(LPD.HoursPerDay,8) AND 
isnull(S.isContract,0) = 0 THEN ISNULL(SUM(T.HoursDone),0) - ISNULL(LPD.HoursPerDay,8) - 
			(CASE WHEN MTRC.Value Like '%Leave%' THEN ISNULL(SUM(T.HoursDone),0) ELSE 0 END) - 
			(CASE WHEN MTRC.Value Like '%Travel%' THEN ISNULL(SUM(T.HoursDone),0) ELSE 0 END)
		ELSE
			0
		END  as [OvertimeHours]
FROM #TSCalendar TSC
LEFT JOIN (SELECT * From Timesheet WHERE CAST(TimesheetDate as date) >= CAST(@FirstDate as date) AND CAST(TimesheetDate as date) <= CAST(@LastDate as date)) T
	ON cast(TSC.Date as date) = cast(T.TimesheetDate as date) AND TSC.DeveloperID = (CASE WHEN @ISReport = 0 THEN T.DeveloperID ELSE TSC.DeveloperID END) 
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
	ON T.DeveloperID = U.UserID 
LEFT JOIN (SELECT StaffID,StaffNum,StaffPicture, Firstname, Surname, IsActive,LeaveProfileID,isContract FROM Staff) S
	ON U.StaffID = S.StaffID 
LEFT JOIN (SELECT LeavedefaultID, HoursPerDay, WorkDays FROM LeaveProfileDetails) LPD
	ON isnull(S.LeaveProfileID,0) = isnull(LPD.LeavedefaultID,0)
LEFT JOIN (SELECT ProjectID, ProjectName FROM Projects) P
	ON T.ProjectID = P.ProjectID 
LEFT JOIN (SELECT ModuleID, ModuleName,TimesheetReportCatID FROM Modules) M
	ON T.ModuleID = M.ModuleID 
LEFT JOIN Lookup MTRC
	ON M.TimesheetReportCatID = MTRC.LookupID
LEFT JOIN (SELECT distinct UserID, ModuleID FROM TimeLeaveIntergration) TLI
	ON (isnull(T.DeveloperID ,0) = isnull(TLI.UserID,0) OR isnull(TLI.UserID,0) = 0 ) AND M.ModuleID = TLI.ModuleID
LEFT JOIN (	SELECT LookupID, Value FROM Lookup WHERE Class LIKE 'Billing Status' 
            UNION ALL SELECT 0, 'Billable'  
            UNION ALL SELECT 1, 'Non-Billable' 
            UNION ALL SELECT 2, 'In Progress'  
            UNION ALL SELECT 3, 'Overtime' 
            UNION ALL SELECT 4, 'Non-Billable, No Cost'
			) BS
	ON T.NeedInvoice = BS.LookupID                                          
WHERE T.TimesheetID is not null
--AND TLI.ModuleID is null
GROUP BY U.UserID, S.Firstname, S.Surname,S.StaffNum,S.StaffPicture,P.ProjectID, P.ProjectName, M.ModuleName,MTRC.Value,LPD.HoursPerDay,s.isContract, BS.Value, Cast(T.TimesheetDate as date), TLI.ModuleID 
	
SELECT [Date],[DeveloperID],[UserName],[EmployeeNo],[StaffPic],[Comments],ProjectID,ProjectName,isnull([TimeSheetType],0) as [TimeSheetType],[TotalHours], TravellingHours,OvertimeHours
FROM #TSCalendar TSC
--LEFT JOIN @TSStats S
--ON TSC.DeveloperID  = S.UserID 
 

DROP TABLE #TSCalendar
DROP TABLE #TSCalDay
DROP TABLE #TSUsers

SET NOCOUNT OFF
GO