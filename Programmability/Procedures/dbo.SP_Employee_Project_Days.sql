SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Employee_Project_Days] AS

SET NOCOUNT ON
SET ANSI_WARNINGS OFF

DECLARE @CycStart as datetime
DECLARE @CycEnd as datetime
SET @CycStart = DATEADD(MONTH, -1, GETDATE())
SET @CycEnd = DATEADD(MONTH, 1, GETDATE())

set nocount on

--Get Data Into temp table

declare @WorkDays table(
  DayInCycle datetime ,
  isWorkDay int,
  isHoliday int
)

DELETE FROM @WorkDays
--Gets a list of all the days in this cycle
WHILE  @CycStart < @CycEnd
Begin
	INSERT INTO @WorkDays
	SELECT @CycStart, Case when datepart(dw,@CycStart) in (2,3,4,5,6) then 1 else 0 END as [WorkDay],0 as [Holiday]
	SET @CycStart = dateadd(d, 1, @CycStart)
End

--marks off holidays
update @WorkDays
Set isWorkDay = 0, isHoliday = 1 
FROM @WorkDays WD 
Inner JOIN  PublicHoliday PH on month(WD.DayinCycle) = month(PH.[Date]) AND  day(WD.DayinCycle) = day(PH.[Date])

AND  Year(WD.DayinCycle) = Year(case when isnull(ph.thisYear,0)=1 then PH.[Date] else WD.DayinCycle end)



SET NOCOUNT OFF

DECLARE 
@dateFrom AS DATETIME, 
@dateTo AS DATETIME
DECLARE @RowCount INT
DECLARE @I INT

DECLARE @IsWorking INT


CREATE TABLE #tmpDate(
DateVal DATETIME
, ClientActivityListID INT
, ClientActivityListItemID INT
, ProjectID INT
, ModuleID INT
, StartDate DateTime
, EndDate DateTime
, UserID INT
, HourPerDay INT
, TotalHours INT

, DayInCycle DATETIME
, isWorkDay bit
, isHoliday bit
, DailyWorkingHrs INT
, TotalCapturedHrs FLOAT
, [Billable] VARCHAR
);


SET @RowCount = (SELECT MAX(ClientActivityListID) FROM ClientActivityList) 
SET @I = 0 

WHILE (@I <= @RowCount)
	BEGIN
	SET @I = (SELECT Min(ClientActivityListID) FROM ClientActivityList WHERE ClientActivityListID > @I) 
	SET @dateFrom = (SELECT StartDate FROM ClientActivityList WHERE ClientActivityListID = @I)
	SET @dateTo =  (SELECT DateDue FROM ClientActivityList WHERE ClientActivityListID = @I)

		WHILE @dateFrom <= @dateTo
		BEGIN
		
		SET NOCOUNT ON
		
		INSERT INTO #tmpDate 


		SELECT DISTINCT 
			DateFROM
			,ClientActivityListID
			,ClientActivityListItemID 
			,ProjectID
			,ModuleID
			,StartDate
			,DateDue
			,AssignedTo
			,HoursPerDay
			,TotalHours
			
			,DayInCycle
			,isWorkDay
			,isHoliday
			,0
			,CapturedHours
			,[Billable]
		FROM @WorkDays WD 
		LEFT JOIN (
			SELECT DISTINCT
				@dateFrom as DateFROM
				, CAL.ClientActivityListID
				, CALI.ClientActivityListItemID
				, CAL.ProjectID
				, CALI.ModuleID
				, CAL.StartDate
				, DateDue
				, CALI.AssignedTo
				, LPD.HoursPerDay
				, DATEDIFF(HOUR,CAL.StartDate, CAL.DateDue) as TotalHours 
				, CapturedHours
				,[Billable]
			FROM ClientActivityList CAL
			LEFT JOIN (
				SELECT * FROM ClientActivityListItem
			) CALI ON CALI.ClientActivityListID = CAL.ClientActivityListID
			LEFT JOIN (
				SELECT * FROM Users
			) U ON U.UserID = CALI.AssignedTo
			LEFT JOIN (
				SELECT * FROM Staff
			) S ON S.StaffID = U.StaffID
			LEFT JOIN (
				SELECT * FROM LeaveProfileDetails
			) LPD ON LPD.LeavedefaultID = S.LeaveProfileID
			LEFT JOIN (
				SELECT DISTINCT 
					ModuleID
					, ProjectID
					, developerID
					, TimesheetDate
					, SUM(hoursdone) as CapturedHours 
					, CASE ISNULL(NeedInvoice,0) WHEN 0 THEN 'No' ELSE 'Yes' END AS [Billable]
				FROM timesheet
				GROUP BY ModuleID, ProjectID, developerID,TimesheetDate,NeedInvoice
			) T 
			ON T.ModuleID = CALI.ModuleID 
			AND T.ProjectID = CAL.ProjectID
			AND T.DeveloperID = CALI.AssignedTo
			AND CONVERT(VARCHAR,T.TimesheetDate,111) = CONVERT(VARCHAR,@dateFrom,111)
			
			WHERE CAL.ClientActivityListID = @I 
			AND CAL.ProjectID IS NOT NULL
			AND CALI.ClientActivityListItemID IS NOT NULL
			AND CALI.AssignedTo IS NOT NULL
		) PD ON 
		CONVERT(VARCHAR,PD.DateFROM,111) = CONVERT(VARCHAR,WD.DayInCycle,111)
		

				SET @dateFrom = DATEADD(DAY, 1, @dateFrom)
				
		END

END  


--SELECT * FROM #tmpDate WHERE ProjectID IS NOT NULL ORDER BY DayInCycle-- WHERE DayInCycle = '2013-10-10 00:00:00.000'

UPDATE #tmpDate SET HourPerDay = 0 WHERE isWorkDay = 0
UPDATE #tmpDate SET TotalHours = 0 WHERE isWorkDay = 0

SET NOCOUNT OFF
SET ANSI_WARNINGS ON




SELECT DISTINCT 
	ProjectName
	,Projectnum
	,ModuleName
	,Employee
	,SUM(ISNULL(HourPerDay,0)) as [Hours Per Day]
	,SUM(ISNULL(TotalHours,0)) as [Total Project Hours]
	,CONVERT(VARCHAR,DayinCycle,111) as DayinCycle
	,DAY(DayinCycle) as [Day]
	,MONTH(DayinCycle) as [Month]
	,YEAR(DayinCycle) as [Year]
	,DATEPART( wk, DayinCycle) as [Week]
	,CASE DATEPART(WEEKDAY, DayinCycle)
		WHEN 1 THEN 'SUN' 
		WHEN 2 THEN 'MON' 
		WHEN 3 THEN 'TUE' 
		WHEN 4 THEN 'WED' 
		WHEN 5 THEN 'THU' 
		WHEN 6 THEN 'FRI' 
		WHEN 7 THEN 'SAT' 
	END as [DaysOfWeek]
	,isWorkDay
	,isHoliday 
	,TotalCapturedHrs
	,[Billable]
FROM #tmpDate TD
LEFT JOIN (SELECT ProjectID,ProjectName,ProjectNum FROM Projects) P 
ON P.ProjectID = TD.ProjectID
LEFT JOIN (SELECT ModuleID, ModuleName FROM Modules) M 
ON M.ModuleID = TD.ModuleID
LEFT JOIN (SELECT UserID, ISNULL(Firstname,'') + ' ' + ISNULL(Surname,'') as Employee FROM Users) U 
ON U.UserID = TD.UserID

GROUP BY P.ProjectName,P.Projectnum,M.ModuleName,U.Employee,TD.DayInCycle,TD.isWorkDay,TD.isHoliday, TD.TotalCapturedHrs, [Billable]
ORDER BY DayInCycle


DROP TABLE [dbo].#tmpDate
GO