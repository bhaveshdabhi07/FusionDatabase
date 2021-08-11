SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_GetHRWidgets]
(@UserID NVarchar(MAX),
@StartDate DateTime,
@EndDate DateTime,
@DivisionID NVarchar(Max),
@BusinessUnit NVarchar(MAx),
@ReportCategoryID NVarchar(MAX),
@WidgetName varchar(500))

AS

-----------------------------------
--Created By : Freddy Schlechter
--Created Date : 2020-11-06
--Modified By : Freddy Schlechter
--Modified Date : 2021-06-09
--Comments : Added new widget for head count by role
-----------------------------------

-----Test Params
--DECLARE @UserID NVarchar(MAX) = NULL
--DECLARE @StartDate DateTime = '2020-08-01'
--DECLARE @EndDate DateTime = '2020-12-31'
--DECLARE @DivisionID NVarchar(Max) = NULL
--DECLARE @BusinessUnit NVarchar(MAx) = NULL
--DECLARE @ReportCateGoryID NVarchar(MAX) = NULL
--DECLARE @WidgetName varchar(500) = 'HeadCountByStaffType'

IF (@WidgetName = 'HeadCountByStaffType')
BEGIN
Select 
	Distinct
		A.[name],
		Convert(decimal(18,2),SUM(A.Y)) as Y
	From (
			SElect
				CASE WHEN S.ispermanent = 1 THEN 'Permanent' 
					WHEN S.IsContractor = 1 THEN 'Contract' 
					WHEN S.IsOther = 1 THEN 'Other'
					WHEN ISNULL(S.IsPermanent,0) = 0 AND ISNULL(S.IsContractor,0) = 0 AND ISNULL(S.IsOther,0) = 0 THEN 'None' END as [name],
					Count(*) as [y]
			From Staff S
			Left Join Users U
			ON S.StaffID = U.StaffID
			Left Join Lookup LD
			ON S.Departmentid = LD.LookupID
			Left Join Lookup JD
			ON S.JobDepartment = JD.LookupID
			Left Join UserReportCategories UR
			ON U.UserID = UR.UserID
			Where (@UserID IS NULL OR CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
			AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
			AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0))
			Group By S.ispermanent,S.IsContractor,S.isOther) A
Group By [name]
END

IF (@WidgetName = 'HeadCountBusinessUnitRole')
BEGIN
Select
JD.Value as [name],
POS.Value as [Role],
Convert(decimal(18,2),Count(*)) as [y]
From Staff S
Left Join Users U
ON S.StaffID = U.StaffID
Left Join Lookup LD
ON S.Departmentid = LD.LookupID
Left Join Lookup JD
ON S.JobDepartment = JD.LookupID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Left Join Lookup POS
ON S.position = POS.LookupID
Where S.position IS NOT NULL AND S.JobDepartment IS NOT NULL AND (@UserID IS NULL OR CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0))
Group By JD.Value,POS.Value
Order By JD.Value,POS.Value DESC
END

IF (@WidgetName = 'HeadCountDivisionBURole')
BEGIN
Select
LD.Value as [name],
POS.Value as [Role],
Convert(decimal(18,2),Count(*)) as [y]
From Staff S
Left Join Users U
ON S.StaffID = U.StaffID
Left Join Lookup LD
ON S.Departmentid = LD.LookupID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Left Join Lookup POS
ON S.position = POS.LookupID
Where S.Departmentid IS NOT NULL AND S.position IS NOT NULL AND (@UserID IS NULL OR CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0))
Group By POS.Value,LD.Value
Order By LD.Value,POS.Value DESC
END

IF (@WidgetName = 'HeadCountTrend')
BEGIN
DECLARE @CalDay datetime = @StartDate
CREATE TABLE __Calendar
(Calendar datetime)

WHILE (@EndDate > @CalDay)
BEGIN
Insert Into __Calendar (Calendar)
Values (@CalDay)
Set @CalDay = DATEADD(MONTH,1,@CalDay)
END

Select
MONTH(C.Calendar) as [Month],
YEAR(C.Calendar) as [Year],
Convert(decimal(18,2),Count(*)) as [y]
From __Calendar C
Left Join Staff S
ON C.Calendar > S.DateEmployed ANd (C.Calendar < ISNULL(S.TerminationDate,DATEADD(day,1,@EndDate)) OR S.TerminationDate = '1899-12-31 00:00:00.000')
Left Join Users U
ON S.StaffID = U.StaffID
Left Join Lookup LD
ON S.Departmentid = LD.LookupID
Left Join Lookup JD
ON S.JobDepartment = JD.LookupID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Where (@DivisionID is null OR CharIndex(',' + convert(varchar,S.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
Group by YEAR(C.Calendar) , MONTH(C.Calendar)
Order By YEAR(C.Calendar) , MONTH(C.Calendar)
Drop Table __Calendar
END


IF (@WidgetName = 'HeadCountStartersLeaversNetGrowth')
BEGIN

CREATE TABLE __HeadCountStartersLeaversNetGrowth
([Year] int,
[Month] int,
Starters int,
Leavers int)

DECLARE @CalD datetime = @StartDate
CREATE TABLE __Calendar
(Calendar Date)

WHILE (@EndDate >= @CalD)
BEGIN
Insert Into __Calendar (Calendar)
Values (@CalD)
Set @CalD = DATEADD(day,1,@CalD)
END

Insert Into __HeadCountStartersLeaversNetGrowth ([Year],[Month],Starters,Leavers)
Select
CC.Year,
CC.Month,
SUM(CC.Starters) as Starters,
SUM(CC.Leavers) as Leavers
from
(Select
YEAR(C.CAlendar) as [Year],
MONTH(C.Calendar) as [Month],
CASE WHEN EMP.StaffID IS NULL THEN 0 ELSE 1 END as [Starters],
0 as [Leavers]
From __Calendar C
Left Join (select * from Staff where TerminationDate = '1899-12-31 00:00:00.000' OR DateEmployed > TerminationDate) EMP
ON CAST(EMP.DateEmployed as Date) = C.Calendar
Left Join Users US
ON EMP.StaffID = US.StaffID
Left Join UserReportCategories USR
ON US.UserID = USR.UserID
Where (@DivisionID is null OR CharIndex(',' + convert(varchar,EMP.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,USR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)

UNION ALL

Select
YEAR(C.CAlendar) as [Year],
MONTH(C.Calendar) as [Month],
0 as [Starters],
CASE WHEN TER.StaffID IS NULL THEN 0 ELSE 1 END as [Leavers]
From __Calendar C
Left Join (select * from Staff where DateEmployed < TerminationDate) TER
ON CAST(TER.TerminationDate as Date) = C.Calendar
Left Join Users U
ON TER.StaffID = U.StaffID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Where (@DivisionID is null OR CharIndex(',' + convert(varchar,TER.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
)CC
Group By CC.Year,CC.Month
Order By CC.Year ,CC.Month

Select
H.[Year],
H.[Month],
H.Starters,
H.Leavers,
H.Starters - H.Leavers as [Nett]
From __HeadCountStartersLeaversNetGrowth H

Drop Table __Calendar
Drop Table __HeadCountStartersLeaversNetGrowth

END

IF (@WidgetName = 'HeadCountByRace')
BEGIN
DECLARE @DayCal datetime = @StartDate
CREATE TABLE __Calendar
(Calendar datetime)

WHILE (@EndDate > @DayCal)
BEGIN
Insert Into __Calendar (Calendar)
Values (@DayCal)
Set @DayCal = DATEADD(MONTH,1,@DayCal)
END

Select
MONTH(C.Calendar) as [Month],
YEAR(C.Calendar) as [Year],
R.Value as [Race],
Convert(decimal(18,2),Count(*)) as [y]
From __Calendar C
Left Join Staff S
ON C.Calendar > S.DateEmployed ANd (C.Calendar < ISNULL(S.TerminationDate,DATEADD(day,1,@EndDate)) OR S.TerminationDate = '1899-12-31 00:00:00.000')
Left Join Lookup R
ON S.Ethnicity = R.LookupID
Left Join Users U
ON S.StaffID = U.StaffID
Left Join Lookup LD
ON S.Departmentid = LD.LookupID
Left Join Lookup JD
ON S.JobDepartment = JD.LookupID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Where S.Ethnicity IS NOT NULL AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
Group by YEAR(C.Calendar) , MONTH(C.Calendar), R.Value
Order By YEAR(C.Calendar) , MONTH(C.Calendar)
Drop Table __Calendar
END

IF (@WidgetName = 'HeadCountByGender')
BEGIN
DECLARE @DayCals datetime = @StartDate
CREATE TABLE __Calendar
(Calendar datetime)

WHILE (@EndDate > @DayCals)
BEGIN
Insert Into __Calendar (Calendar)
Values (@DayCals)
Set @DayCals = DATEADD(MONTH,1,@DayCals)
END

Select
MONTH(C.Calendar) as [Month],
YEAR(C.Calendar) as [Year],
G.Value as [Gender],
Convert(decimal(18,2),Count(*)) as [y]
From __Calendar C
Left Join Staff S
ON C.Calendar > S.DateEmployed ANd (C.Calendar < ISNULL(S.TerminationDate,DATEADD(day,1,@EndDate)) OR S.TerminationDate = '1899-12-31 00:00:00.000')
Left Join Lookup G
ON S.Gender = G.LookupID
Left Join Users U
ON S.StaffID = U.StaffID
Left Join Lookup LD
ON S.Departmentid = LD.LookupID
Left Join Lookup JD
ON S.JobDepartment = JD.LookupID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Where S.Gender IS NOT NULL AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
Group by YEAR(C.Calendar) , MONTH(C.Calendar), G.Value
Order By YEAR(C.Calendar) , MONTH(C.Calendar)
Drop Table __Calendar
END

IF (@WidgetName = 'HeadCountByRole')
BEGIN
Select
*
From (
SElect
L.Value as [name],
Convert(decimal(18,2),Count(*)) as [y]
From Staff S
Left Join Lookup L
ON S.position = L.LookupID
Left Join Users U
ON S.StaffID = U.StaffID
Left Join Lookup LD
ON S.Departmentid = LD.LookupID
Left Join Lookup JD
ON S.JobDepartment = JD.LookupID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Where S.position IS NOT NULL AND (@UserID IS NULL OR CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0))
Group By L.Value) N
Where N.y > 0
Order By N.y DESC
END

IF (@WidgetName = 'LeaveComparisonReport')
BEGIN

DECLARE @DayC datetime = DateAdd(year,-3,@StartDate)
CREATE TABLE __Calendar
(Calendar datetime)

WHILE (@EndDate > @DayC)
BEGIN
Insert Into __Calendar (Calendar)
Values (@DayC)
Set @DayC = DATEADD(day,1,@DayC)
END

Select
LT.LeaveType as [name],
YEAR(C.Calendar) as [Year],
Convert(decimal(18,2),SUM(L.NoDaysTaken)) as [y]
From __Calendar C
Left Join Leave L
ON C.Calendar = CAST(L.StartDate as Date)
Left Join Staff S
ON L.UserID = S.StaffID
Left Join LeaveType LT
ON L.LeaveTypeID = LT.LeaveTypeID
Left Join Users U
ON S.StaffID = U.StaffID
Left Join Lookup LD
ON S.Departmentid = LD.LookupID
Left Join Lookup JD
ON S.JobDepartment = JD.LookupID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Where LT.LeaveType IS NOT NULL
AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
Group By LT.LeaveType,YEAR(C.Calendar)
Order By LT.LeaveType

Drop Table __Calendar
END
GO