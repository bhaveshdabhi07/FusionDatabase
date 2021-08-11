SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Global_Appointment_Targets]
(@FromDate datetime,
@ToDate datetime,
@ReportCategoryID nvarchar(max),
@Type varchar(max))
as

-------------------------------------
--Created By	:		Freddy Schlechter
--Created Date	:		28/07/2020
--Modified By	:		Freddy Schlechter
--Modified Date	:		14/08/2020
--Comments		:		Changed SP to work on Percentage

--TestParams
--DECLARE @FromDate as datetime = '2020-05-04 00:00:00'
--DECLARE @ToDate as datetime = '2020-08-04 00:00:00'
--DECLAre @ReportCategoryID as nvarchar(max) = NULL
--DECLARE @DivisionID as nvarchar(max) = NULL
--DECLARE @USerID as nvarchar(max) = NULL
--DECLARE @Type as varchar(max) = 'Global'



DECLARE @CalDay as datetime

IF OBJECT_ID('tempdb..#CalDay') IS NOT NULL
DROP TABLE #CalDay

IF OBJECT_ID('tempdb..#TempTable') IS NOT NULL
DROP TABLE #TempTable

CREATE TABLE #CalDay
(
	Dates date,
	Weekno int
)
SET @CalDay = @FromDate
WHILE @CalDay <= @ToDate
BEGIN
INSERT INTO #CalDay (Dates)
Values (@CalDay)
Set @CalDay = DATEADD(Day,1,@CalDay)
END

Update #CalDay
Set Weekno = DATEPART(week,Dates)

CREATE TABLE #TempTable
(
	Target int,
	CompletedApps int,
	PlannedApps int,
	WeekNo int
)
IF @Type = 'Global'
BEGIN
Insert Into #TempTable (Target,CompletedApps,PlannedApps,WeekNo)

Select 
UT.Quantity as [Target],
CASE WHEN CAPP.Held = 1 THEN Count(CAPP.AppointmentID) ELSE 0 END as [CompletedApps],
CASE WHEN ISNULL(CAPP.Held,0) = 0 THEN Count(CAPP.AppointmentID) ELSE 0 END as [PlannedApps],
CAPP.Weekno as Weekno
From #CalDay CC
Left Join (SElect * FRom #CalDay C
			LEFT JOIN Appointment A
			ON CAST(A.Date as date) = C.Dates 
			Where C.Dates BETWEEN @FromDate AND @ToDate) CAPP
ON CC.Weekno = CAPP.Weekno
LEft Join Users U
ON CAPP.ForUserID = U.UserID
Left Join (Select SUM(Quantity) as Quantity From USerTargets Where Activity = 'Appointments') UT
ON 1=1
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Left Join Lookup L
ON UR.ReportCategoryID = L.LookupID
Group By CAPP.Weekno,CAPP.Held,UT.Quantity
;
WITH CTE AS (
Select 
	CONVERT(decimal(18,2),MAX(Target)) as [Target],
	Convert(decimal(18,2),SUM(CompletedApps)) as [CompletedApps],
	Convert(decimal(18,2),SUM(PlannedApps)) as [PlannedApps],
	'WK' + CAST(WeekNo as varchar(50)) as WeekNo
From #TempTable
Group By WeekNo
)

Select 
	100.00 AS [Target],
	Convert(decimal(18,2),(CASE WHEN CompletedApps > 0 THEN CompletedApps/ Target ELSE 0 END)) *100 as [CompletedApps],
	Convert(Decimal(18,2),(CASE WHEN PlannedApps > 0 THEN PlannedApps / Target ELSE 0 END)) * 100 as [PlannedApps],
	WeekNo
From CTE
END

IF @Type = 'Filtered'
BEGIN
Insert Into #TempTable (Target,CompletedApps,PlannedApps,WeekNo)

Select 
UT.Quantity as [Target],
CASE WHEN CAPP.Held = 1 THEN Count(CAPP.AppointmentID) ELSE 0 END as [CompletedApps],
CASE WHEN ISNULL(CAPP.Held,0) = 0 THEN Count(CAPP.AppointmentID) ELSE 0 END as [PlannedApps],
CAPP.Weekno as Weekno
From #CalDay CC
Left Join (SElect * FRom #CalDay C
			LEFT JOIN Appointment A
			ON CAST(A.Date as date) = C.Dates 
			Where C.Dates BETWEEN @FromDate AND @ToDate) CAPP
ON CC.Weekno = CAPP.Weekno
LEft Join Users U
ON CAPP.ForUserID = U.UserID
Left Join (Select SUM(Quantity) as Quantity,UserID From USerTargets Where Activity = 'Appointments' Group By UserID) UT
ON CAPP.userid = UT.UserID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Left Join Lookup L
ON UR.ReportCategoryID = L.LookupID
Where (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
Group By CAPP.Weekno,CAPP.Held,UT.Quantity

;
WITH CTE AS (
Select 
	CONVERT(decimal(18,2),MAX(Target)) as [Target],
	Convert(decimal(18,2),SUM(CompletedApps)) as [CompletedApps],
	Convert(decimal(18,2),SUM(PlannedApps)) as [PlannedApps],
	'WK' + CAST(WeekNo as varchar(50)) as WeekNo
From #TempTable
Group By WeekNo
)

Select 
	100.00 AS [Target],
	Convert(decimal(18,2),(CASE WHEN CompletedApps > 0 THEN CompletedApps/ Target ELSE 0 END)) *100 as [CompletedApps],
	Convert(Decimal(18,2),(CASE WHEN PlannedApps > 0 THEN PlannedApps / Target ELSE 0 END)) * 100 as [PlannedApps],
	WeekNo
From CTE

END
GO