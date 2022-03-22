SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GlobalHRReports]
(@StartDate datetime,
@EndDate datetime,
@StaffID nvarchar(max),
@DivisionID nvarchar(max),
@BusinessUnitID nvarchar(max),
@ReportCategoryID nvarchar(max),
@StaffType nvarchar(max),
@Gender nvarchar(max),
@PhysicallyDisabled nvarchar(max),
@Status nvarchar(max),
@ReportName varchar(500))
AS

--------------------------------------------
--Created By : Freddy Schlechter
--Created Date : 2020-11-06
--Modified by :
--Modified Date :
--Comments :
--------------------------------------------

----Test Params
--DECLARE @StartDate datetime = '2019-02-01'
--DECLARE @EndDate datetime = '2020-02-29'
--DECLARE @UserID nvarchar(max) = NULL
--DECLARE @DivisionID nvarchar(max) = NULL
--DECLARE @BusinessUnitID nvarchar(max) = NULL
--DECLARE @ReportCategoryID nvarchar(max) = NULL
--DECLARE @StaffType nvarchar(max) = NULL
--DECLARE @Gender nvarchar(max) = NULL
--DECLARE @ReportName varchar(500) = 'StaffAnniversaryReport'
--DECLARE @StaffID nvarchar(max) = NULL

IF (@ReportName = 'StaffDetails')
BEGIN
Select
S.Firstname + ' ' + S.Surname as [StaffName],
S.StaffPicture,
S.StaffNum,
S.PassportNum,
S.IDNum,
POS.Value as [JobTitle],
LD.Value as [Division],
JD.Value as [BusinessUnit],
R.Value as [Race],
G.Value as [Gender],
(CASE WHEN ISNULL(S.ispermanent,0) = 1 THEN 'Permanent' ELSE '' END) + 
(CASE WHEN ISNULL(S.IsContractor,0) = 1 THEN (CASE WHEN ISNULL(S.ispermanent,0) = 1 THEN ', ' ELSE '' END) + 'Contractor' ELSE '' END) + 
(CASE WHEN ISNULL(S.isOther,0) = 1 THEN (CASE WHEN ISNULL(S.ispermanent,0) = 1 OR ISNULL(S.IsContractor,0) = 1 THEN ', ' ELSE '' END) + 'Other' ELSE '' END) AS [StaffType],
Cit.Value AS [Citizinship],
S.VisaExpiryDate,
S.DateEmployed,
S.TerminationDate,
DIS.Value as [PhysicalDisability],
S.Email,
S.BusinessEmail
From Staff S
Left Join Users U
ON S.StaffID = U.StaffId
Left Join Lookup LD
ON S.Departmentid = LD.LookupID
Left Join Lookup JD
ON S.JobDepartment = JD.LookupID
Left Join Lookup POS
ON S.position = POS.LookupID
Left Join Lookup R
ON S.Ethnicity = R.LookupID
Left Join Lookup G
ON S.Gender = G.LookupID
Left Join Lookup Cit
ON S.Citizenship = Cit.LookupID
Left Join Lookup DIS
ON S.PhysicallyDisabled = DIS.LookupID
Left Join UserReportCategories UR
ON U.USerID = UR.UserID
Where (@StaffID IS NULL OR CharIndex(',' + convert(varchar,S.StaffID) +',' ,  ',' + @StaffID + ',') > 0)
AND (@BusinessUnitID is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnitID + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND (@StaffType IS NULL 
OR (CASE WHEN CharIndex(',' + '1' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.ispermanent,0) ELSE 0 END) = 1
OR (CASE WHEN CharIndex(',' + '2' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.IsContractor,0) ELSE 0 END)  = 1
OR (CASE WHEN CharIndex(',' + '3' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.isOther,0) ELSE 0 END) = 1
)
AND (@Gender IS NULL OR CharIndex(',' + convert(varchar,S.Gender) +',' ,  ',' + @Gender + ',') > 0)
AND (@PhysicallyDisabled IS NULL OR CharIndex(',' + convert(varchar,S.PhysicallyDisabled) +',' ,  ',' + @PhysicallyDisabled + ',') > 0)
AND (@Status IS NULL OR S.isActive = (CASE WHEN CharIndex(',' + LOWER(@Status) +',' ,  ',' + 'active' + ',') > 0 THEN 1 WHEN CharIndex(',' + LOWER(@Status) +',' ,  ',' + 'inactive' + ',') > 0 THEN 0 ELSE S.isActive END))
AND ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(S.DateEmployed as date) >= CAST(@StartDate as date) AND CAST(S.DateEmployed as date) <= CAST(@EndDate as date))
OR (CAST(S.TerminationDate as date) >= CAST(@StartDate as date) AND CAST(S.TerminationDate as date) <= CAST(@EndDate as date)))
END

IF (@ReportName = 'HeadCountStartersLeavers')
BEGIN
DECLARE @CalDays datetime = @StartDate
CREATE TABLE __Calendar
(Calendar Date)

WHILE (@EndDate >= @CalDays)
BEGIN
Insert Into __Calendar (Calendar)
Values (@CalDays)
Set @CalDays = DATEADD(day,1,@CalDays)
END

IF OBJECT_ID('tempdb.dbo.#TEMP', 'U') IS NOT NULL
  DROP TABLE #TEMP;

--temp table to store pre filtered data
CREATE TABLE #TEMP 
(   
[Year] int,
[Month] int,
BusinessUnit varchar(5000),
Division varchar(5000),
StaffType varchar(5000),
Position varchar(5000),
FYQuarter varchar(5000),
Starters int,
StarterName varchar(5000),
DateEmployed datetime,
LeaverName varchar(5000),
TerminationDate datetime,
Leavers int
)

INSERT INTO #TEMP
Select
YEAR(C.CAlendar) as [Year],
MONTH(C.Calendar) as [Month],
JD.Value as [BusinessUnit],
LD.Value As [Division],
(CASE WHEN ISNULL(EMP.ispermanent,0) = 1 THEN 'Permanent' ELSE '' END) + 
(CASE WHEN ISNULL(EMP.IsContractor,0) = 1 THEN (CASE WHEN ISNULL(EMP.ispermanent,0) = 1 THEN ', ' ELSE '' END) + 'Contractor' ELSE '' END) + 
(CASE WHEN ISNULL(EMP.isOther,0) = 1 THEN (CASE WHEN ISNULL(EMP.ispermanent,0) = 1 OR ISNULL(EMP.IsContractor,0) = 1 THEN ', ' ELSE '' END) + 'Other' ELSE '' END) AS [StaffType],
P.Value as [Position],
DATENAME(Quarter,C.CAlendar) as [FYQuarter],
(CASE WHEN EMP.StaffID IS NOT NULL THEN 1 ELSE 0 END) as [Starters],
(CASE WHEN EMP.StaffID IS NOT NULL THEN EMP.Firstname + ' ' + EMP.Surname ELSE null END) as StarterName,
EMP.DateEmployed,
null as LeaverName,
null as TerminationDate,
0 as [Leavers]
From __Calendar C
Left Join Staff EMP
ON CAST(EMP.DateEmployed as Date) = C.Calendar
Left Join Users U
ON EMP.StaffID = U.StaffID
Left Join Lookup LD
ON EMP.Departmentid = LD.LookupID
Left Join Lookup JD
ON EMP.JobDepartment = JD.LookupID
Left Join Lookup P
ON EMP.position = P.LookupID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Where (EMP.TerminationDate = '1899-12-31 00:00:00.000' OR EMP.DateEmployed > EMP.TerminationDate)
AND (@BusinessUnitID is null OR CharIndex(',' + convert(varchar,EMP.JobDepartment) +',' ,  ',' + @BusinessUnitID + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,EMP.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND (@StaffType IS NULL 
OR (CASE WHEN CharIndex(',' + '1' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(EMP.ispermanent,0) ELSE 0 END) = 1
OR (CASE WHEN CharIndex(',' + '2' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(EMP.IsContractor,0) ELSE 0 END)  = 1
OR (CASE WHEN CharIndex(',' + '3' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(EMP.isOther,0) ELSE 0 END) = 1
)
AND (@Gender IS NULL OR CharIndex(',' + convert(varchar,EMP.Gender) +',' ,  ',' + @Gender + ',') > 0)
AND (@PhysicallyDisabled IS NULL OR CharIndex(',' + convert(varchar,EMP.PhysicallyDisabled) +',' ,  ',' + @PhysicallyDisabled + ',') > 0)

UNION ALL

Select
YEAR(C.CAlendar) as [Year],
MONTH(C.Calendar) as [Month],
JD.Value as [BusinessUnit],
LD.Value As [Division],
(CASE WHEN ISNULL(TER.ispermanent,0) = 1 THEN 'Permanent' ELSE '' END) + 
(CASE WHEN ISNULL(TER.IsContractor,0) = 1 THEN (CASE WHEN ISNULL(TER.ispermanent,0) = 1 THEN ', ' ELSE '' END) + 'Contractor' ELSE '' END) + 
(CASE WHEN ISNULL(TER.isOther,0) = 1 THEN (CASE WHEN ISNULL(TER.ispermanent,0) = 1 OR ISNULL(TER.IsContractor,0) = 1 THEN ', ' ELSE '' END) + 'Other' ELSE '' END) AS [StaffType],
P.Value as [Position],
DATENAME(Quarter,C.CAlendar) as [FYQuarter],
0 as [Starters],
null as StarterName,
null as DateEmployed,
(CASE WHEN TER.StaffID IS NOT NULL THEN TER.Firstname + ' ' + TER.Surname ELSE null END) as LeaverName,
TER.TerminationDate,
(CASE WHEN TER.StaffID IS NOT NULL THEN 1 ELSE 0 END) as [Leavers]
From __Calendar C
Left Join Staff TER
ON CAST(TER.TerminationDate as Date) = C.Calendar
Left Join Users UT
ON TER.StaffID = UT.StaffID
Left Join Lookup LD
ON TER.Departmentid = LD.LookupID
Left Join Lookup JD
ON TER.JobDepartment = JD.LookupID
Left Join Lookup P
ON TER.position = P.LookupID
Left Join UserReportCategories UTR
ON UT.UserID = UTR.UserID
Where TER.DateEmployed < TER.TerminationDate AND
(@BusinessUnitID is null OR CharIndex(',' + convert(varchar,TER.JobDepartment) +',' ,  ',' + @BusinessUnitID + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,TER.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UTR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND (@StaffType IS NULL 
OR (CASE WHEN CharIndex(',' + '1' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(TER.ispermanent,0) ELSE 0 END) = 1
OR (CASE WHEN CharIndex(',' + '2' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(TER.IsContractor,0) ELSE 0 END)  = 1
OR (CASE WHEN CharIndex(',' + '3' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(TER.isOther,0) ELSE 0 END) = 1
)
AND (@Gender IS NULL OR CharIndex(',' + convert(varchar,TER.Gender) +',' ,  ',' + @Gender + ',') > 0)
AND (@PhysicallyDisabled IS NULL OR CharIndex(',' + convert(varchar,TER.PhysicallyDisabled) +',' ,  ',' + @PhysicallyDisabled + ',') > 0)

Select 
CC.Year,
CC.Month,
CC.BusinessUnit,
CC.Division,
CC.FYQuarter,
SUM(CC.Starters) as Starters,
SUM(CC.Leavers) as Leavers,
STUFF((SELECT Distinct (CASE WHEN jt.StarterName IS NULL THEN '' ELSE ', ' + CAST(jt.StarterName as varchar(max)) + 
(CASE WHEN jt.Position IS NOT NULL THEN ' | ' + CAST(jt.Position as varchar(max)) ELSE '' END) +
(CASE WHEN jt.StaffType IS NOT NULL THEN ' | ' + CAST(jt.StaffType as varchar(max)) ELSE '' END) + '~' + CONVERT(varchar, jt.DateEmployed, 103) END) [text()]
         FROM #TEMP jt
         WHERE jt.Year = CC.Year AND jt.Month = CC.Month AND jt.Division = CC.Division 
		 AND jt.BusinessUnit = CC.BusinessUnit AND jt.FYQuarter = CC.FYQuarter
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as StartersName,
STUFF((SELECT Distinct (CASE WHEN jt.LeaverName IS NULL THEN '' ELSE ', ' + CAST(jt.LeaverName as varchar(max)) + 
(CASE WHEN jt.Position IS NOT NULL THEN ' | ' + CAST(jt.Position as varchar(max)) ELSE '' END) +
(CASE WHEN jt.StaffType IS NOT NULL THEN ' | ' + CAST(jt.StaffType as varchar(max)) ELSE '' END) + '~' + CONVERT(varchar, jt.TerminationDate, 103) END) [text()]
         FROM #TEMP jt
         WHERE jt.Year = CC.Year AND jt.Month = CC.Month AND jt.Division = CC.Division 
		 AND jt.BusinessUnit = CC.BusinessUnit AND jt.FYQuarter = CC.FYQuarter
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as LeaversName
from
#TEMP CC
Group By CC.Year,CC.Month,CC.BusinessUnit,CC.Division,CC.FYQuarter
Order By CC.Year,CC.Month

Drop Table __Calendar

END


IF (@ReportName = 'HeadCountByRace')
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
YEAR(C.Calendar) as [Year] ,
MONTH(C.Calendar) as [Month],
LD.Value as [Division],
JD.Value as [BusinessUnit],
Count(*) as [StaffCount],
R.Value as [Race]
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
Where (@BusinessUnitID is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnitID + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND (@StaffType IS NULL 
OR (CASE WHEN CharIndex(',' + '1' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.ispermanent,0) ELSE 0 END) = 1
OR (CASE WHEN CharIndex(',' + '2' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.IsContractor,0) ELSE 0 END)  = 1
OR (CASE WHEN CharIndex(',' + '3' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.isOther,0) ELSE 0 END) = 1
)
AND (@Gender IS NULL OR CharIndex(',' + convert(varchar,S.Gender) +',' ,  ',' + @Gender + ',') > 0)
AND (@PhysicallyDisabled IS NULL OR CharIndex(',' + convert(varchar,S.PhysicallyDisabled) +',' ,  ',' + @PhysicallyDisabled + ',') > 0)
Group by YEAR(C.Calendar) , MONTH(C.Calendar), R.Value,LD.Value,JD.Value
Order By YEAR(C.Calendar) , MONTH(C.Calendar), ISNULL(LD.Value,''), ISNULL(JD.Value,'')
Drop Table __Calendar
END


IF (@ReportName = 'HeadCountContractTypeDivision')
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
YEAR(C.Calendar) as [Year] ,
MONTH(C.Calendar) as [Month],
LD.Value as [Division],
JD.Value as [BusinessUnit],
Count(*) as [StaffCount],
(CASE WHEN ISNULL(S.ispermanent,0) = 1 THEN 'Permanent' ELSE '' END) + 
(CASE WHEN ISNULL(S.IsContractor,0) = 1 THEN (CASE WHEN ISNULL(S.ispermanent,0) = 1 THEN ', ' ELSE '' END) + 'Contractor' ELSE '' END) + 
(CASE WHEN ISNULL(S.isOther,0) = 1 THEN (CASE WHEN ISNULL(S.ispermanent,0) = 1 OR ISNULL(S.IsContractor,0) = 1 THEN ', ' ELSE '' END) + 'Other' ELSE '' END) AS [StaffType]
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
Where (@BusinessUnitID is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnitID + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND (@StaffType IS NULL 
OR (CASE WHEN CharIndex(',' + '1' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.ispermanent,0) ELSE 0 END) = 1
OR (CASE WHEN CharIndex(',' + '2' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.IsContractor,0) ELSE 0 END)  = 1
OR (CASE WHEN CharIndex(',' + '3' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.isOther,0) ELSE 0 END) = 1
)
AND (@Gender IS NULL OR CharIndex(',' + convert(varchar,S.Gender) +',' ,  ',' + @Gender + ',') > 0)
AND (@PhysicallyDisabled IS NULL OR CharIndex(',' + convert(varchar,S.PhysicallyDisabled) +',' ,  ',' + @PhysicallyDisabled + ',') > 0)
Group by YEAR(C.Calendar) , MONTH(C.Calendar), LD.Value,JD.Value,S.ispermanent,S.IsContractor,S.isOther
Order By YEAR(C.Calendar) , MONTH(C.Calendar), ISNULL(LD.Value,''), ISNULL(JD.Value,'')
Drop Table __Calendar
END


IF (@ReportName = 'HeadCountByGender')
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
YEAR(C.Calendar) as [Year] ,
MONTH(C.Calendar) as [Month],
LD.Value as [Division],
JD.Value as [BusinessUnit],
Count(*) as [StaffCount],
G.Value as [Gender]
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
Where (@BusinessUnitID is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnitID + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND (@StaffType IS NULL 
OR (CASE WHEN CharIndex(',' + '1' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.ispermanent,0) ELSE 0 END) = 1
OR (CASE WHEN CharIndex(',' + '2' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.IsContractor,0) ELSE 0 END)  = 1
OR (CASE WHEN CharIndex(',' + '3' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.isOther,0) ELSE 0 END) = 1
)
AND (@Gender IS NULL OR CharIndex(',' + convert(varchar,S.Gender) +',' ,  ',' + @Gender + ',') > 0)
AND (@PhysicallyDisabled IS NULL OR CharIndex(',' + convert(varchar,S.PhysicallyDisabled) +',' ,  ',' + @PhysicallyDisabled + ',') > 0)
Group by YEAR(C.Calendar) , MONTH(C.Calendar), G.Value, LD.Value, JD.Value
Order By YEAR(C.Calendar) , MONTH(C.Calendar), ISNULL(LD.Value,''), ISNULL(JD.Value,'')
Drop Table __Calendar
END

IF (@ReportName = 'HeadCountByDisability')
BEGIN
DECLARE @DDayCals datetime = @StartDate
CREATE TABLE __Calendar
(Calendar datetime)

WHILE (@EndDate > @DDayCals)
BEGIN
Insert Into __Calendar (Calendar)
Values (@DDayCals)
Set @DDayCals = DATEADD(MONTH,1,@DDayCals)
END

Select
YEAR(C.Calendar) as [Year] ,
MONTH(C.Calendar) as [Month],
LD.Value as [Division],
JD.Value as [BusinessUnit],
Count(*) as [StaffCount],
G.Value as [PhysicalDisability]
From __Calendar C
Left Join Staff S
ON C.Calendar > S.DateEmployed ANd (C.Calendar < ISNULL(S.TerminationDate,DATEADD(day,1,@EndDate)) OR S.TerminationDate = '1899-12-31 00:00:00.000')
Left Join Lookup G
ON S.PhysicallyDisabled = G.LookupID
Left Join Users U
ON S.StaffID = U.StaffID
Left Join Lookup LD
ON S.Departmentid = LD.LookupID
Left Join Lookup JD
ON S.JobDepartment = JD.LookupID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Where (@BusinessUnitID is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnitID + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND (@StaffType IS NULL 
OR (CASE WHEN CharIndex(',' + '1' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.ispermanent,0) ELSE 0 END) = 1
OR (CASE WHEN CharIndex(',' + '2' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.IsContractor,0) ELSE 0 END)  = 1
OR (CASE WHEN CharIndex(',' + '3' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.isOther,0) ELSE 0 END) = 1
)
AND (@Gender IS NULL OR CharIndex(',' + convert(varchar,S.Gender) +',' ,  ',' + @Gender + ',') > 0)
AND (@PhysicallyDisabled IS NULL OR CharIndex(',' + convert(varchar,S.PhysicallyDisabled) +',' ,  ',' + @PhysicallyDisabled + ',') > 0)
Group by YEAR(C.Calendar) , MONTH(C.Calendar), G.Value, LD.Value, JD.Value
Order By YEAR(C.Calendar) , MONTH(C.Calendar), ISNULL(LD.Value,''), ISNULL(JD.Value,'')
Drop Table __Calendar
END

IF (@ReportName = 'StaffBirthdayDetail')
BEGIN
Select
S.Firstname + ' ' + S.Surname as [StaffName],
S.StaffPicture,
LD.Value as [Division],
JD.Value as [BusinessUnit],
(CASE WHEN ISNULL(S.ispermanent,0) = 1 THEN 'Permanent' ELSE '' END) + 
(CASE WHEN ISNULL(S.IsContractor,0) = 1 THEN (CASE WHEN ISNULL(S.ispermanent,0) = 1 THEN ', ' ELSE '' END) + 'Contractor' ELSE '' END) + 
(CASE WHEN ISNULL(S.isOther,0) = 1 THEN (CASE WHEN ISNULL(S.ispermanent,0) = 1 OR ISNULL(S.IsContractor,0) = 1 THEN ', ' ELSE '' END) + 'Other' ELSE '' END) AS [StaffType],
S.BirthDate,
REP.Firstname + ' ' + REP.Surname AS [ReportsTo],
DATEDIFF(year,S.Birthdate,GetDate()) as [AgeThisYear]
From Staff S
Left Join Users U
ON S.StaffID = U.StaffID
Left Join Lookup LD
ON S.Departmentid = LD.LookupID
Left Join Lookup JD
ON S.JobDepartment = JD.LookupID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Left Join Staff REP
ON S.Appr1 = REP.StaffID
Where ISNULL(S.isActive,0) = 1
AND (@StaffID IS NULL OR CharIndex(',' + convert(varchar,S.StaffID) +',' ,  ',' + @StaffID + ',') > 0)
AND (@BusinessUnitID is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnitID + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND (@StaffType IS NULL 
OR (CASE WHEN CharIndex(',' + '1' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.ispermanent,0) ELSE 0 END) = 1
OR (CASE WHEN CharIndex(',' + '2' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.IsContractor,0) ELSE 0 END)  = 1
OR (CASE WHEN CharIndex(',' + '3' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.isOther,0) ELSE 0 END) = 1
)
AND (@Gender IS NULL OR CharIndex(',' + convert(varchar,S.Gender) +',' ,  ',' + @Gender + ',') > 0)
AND (@PhysicallyDisabled IS NULL OR CharIndex(',' + convert(varchar,S.PhysicallyDisabled) +',' ,  ',' + @PhysicallyDisabled + ',') > 0)
--AND CAST(S.BirthDate as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
AND ((Year(@StartDate) = YEAR(@EndDate) and  CAST(DATEADD(YEAR,Year(@StartDate) - YEAR(s.BirthDate),s.BirthDate) as DATE) BETWEEN 
CAST(@StartDate as DATE) AND CAST(@EndDate as DATE))
or
(Year(@StartDate) != YEAR(@EndDate) and  
((CAST(DATEADD(YEAR,Year(@StartDate) - YEAR(s.BirthDate),s.BirthDate) as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST( DATEADD(yy, DATEDIFF(yy, 0, @StartDate) + 1, -1) as DATE))
or (CAST(DATEADD(YEAR,Year(@EndDate) - YEAR(s.BirthDate),s.BirthDate) as DATE) BETWEEN CAST(DATEADD(yy, DATEDIFF(yy, 0, @EndDate), 0) as DATE) AND CAST(@EndDate as DATE)))
))
END

IF (@ReportName = 'StaffAnniversaryReport')
BEGIN

CREATE TABLE __AnniversaryReport
(StaffName varchar(500),
StaffPicture varchar(5000),
Division varchar(500),
BusinessUnit varchar(500),
StaffType varchar(500),
DateEmployed datetime,
YearsEmployed int,
MonthsEmployed int,
ReportsTo varchar(500))

Insert Into __AnniversaryReport (StaffName,StaffPicture,Division,BusinessUnit,StaffType,DateEmployed,YearsEmployed,MonthsEmployed,ReportsTo)
Select
S.Firstname + ' ' + S.Surname as [StaffName],
S.StaffPicture,
LD.Value as [Division],
JD.Value as [BusinessUnit],
(CASE WHEN ISNULL(S.ispermanent,0) = 1 THEN 'Permanent' ELSE '' END) + 
(CASE WHEN ISNULL(S.IsContractor,0) = 1 THEN (CASE WHEN ISNULL(S.ispermanent,0) = 1 THEN ', ' ELSE '' END) + 'Contractor' ELSE '' END) + 
(CASE WHEN ISNULL(S.isOther,0) = 1 THEN (CASE WHEN ISNULL(S.ispermanent,0) = 1 OR ISNULL(S.IsContractor,0) = 1 THEN ', ' ELSE '' END) + 'Other' ELSE '' END) AS [StaffType],
S.DateEmployed,
CONVERT(int,DATEDIFF(mm, S.DateEmployed, GetDate())) / 12 as [YearsEmployed],
CONVERT(int,DATEDIFF(mm, S.DateEmployed, GetDate())) % 12 as [MonthsEmployed],
REP.Firstname + ' ' + REP.Surname AS [ReportsTo]
From Staff S
Left Join Users U
ON S.StaffID = U.StaffID
Left Join Lookup LD
ON S.Departmentid = LD.LookupID
Left Join Lookup JD
ON S.JobDepartment = JD.LookupID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Left Join Staff REP
ON S.Appr1 = REP.StaffID
Where ISNULL(S.isActive,0) = 1
AND (@StaffID IS NULL OR CharIndex(',' + convert(varchar,S.StaffID) +',' ,  ',' + @StaffID + ',') > 0)
AND (@BusinessUnitID is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnitID + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND (@StaffType IS NULL 
OR (CASE WHEN CharIndex(',' + '1' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.ispermanent,0) ELSE 0 END) = 1
OR (CASE WHEN CharIndex(',' + '2' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.IsContractor,0) ELSE 0 END)  = 1
OR (CASE WHEN CharIndex(',' + '3' +',' ,  ',' + @StaffType + ',') > 0 THEN ISNULL(S.isOther,0) ELSE 0 END) = 1
)
AND (@Gender IS NULL OR CharIndex(',' + convert(varchar,S.Gender) +',' ,  ',' + @Gender + ',') > 0)
AND (@PhysicallyDisabled IS NULL OR CharIndex(',' + convert(varchar,S.PhysicallyDisabled) +',' ,  ',' + @PhysicallyDisabled + ',') > 0)
--AND CAST(S.DateEmployed as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
AND ((Year(@StartDate) = YEAR(@EndDate) and  CAST(DATEADD(YEAR,Year(@StartDate) - YEAR(s.DateEmployed),s.DateEmployed) as DATE) BETWEEN 
CAST(@StartDate as DATE) AND CAST(@EndDate as DATE))
or
(Year(@StartDate) != YEAR(@EndDate) and  
((CAST(DATEADD(YEAR,Year(@StartDate) - YEAR(s.DateEmployed),s.DateEmployed) as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST( DATEADD(yy, DATEDIFF(yy, 0, @StartDate) + 1, -1) as DATE))
or (CAST(DATEADD(YEAR,Year(@EndDate) - YEAR(s.DateEmployed),s.DateEmployed) as DATE) BETWEEN CAST(DATEADD(yy, DATEDIFF(yy, 0, @EndDate), 0) as DATE) AND CAST(@EndDate as DATE)))
))

Select * From __AnniversaryReport
Drop Table __AnniversaryReport
END


IF (@ReportName = 'TerminationReport')
BEGIN
Select
S.Firstname + ' ' + S.Surname as [StaffName],
S.StaffNum,
S.StaffPicture,
LD.Value as [Division],
JD.Value as [BusinessUnit],
S.DateEmployed,
S.TerminationDate,
S.Firstname + ' ' + S.Surname as [ReviewerName],
P.Value as Position,
S.CoreTech,
Sn.Value as SeniorityLevel,
R.Value as Race,
g.Value as Gender,
S.TerminationReason,
S.NewEmployer,
S.ReasonOfRegTermination,
sr.Value as SalaryRelated,
pc.Value as PermissionToContact,
S.Email,
S.Cell
From Staff S
Left Join Users U
ON S.StaffID = U.StaffID
Left Join Lookup LD
ON S.Departmentid = LD.LookupID
Left Join Lookup JD
ON S.JobDepartment = JD.LookupID
Left Join Lookup P
ON S.position = P.LookupID
Left Join Lookup Sn
ON S.SeniorityLevel = Sn.LookupID
Left Join Lookup R
ON S.Ethnicity = R.LookupID
Left Join Lookup g
ON S.Gender = g.LookupID
Left Join Lookup sr
ON S.SalaryRelated = sr.LookupID
Left Join Lookup pc
ON S.PermissionToContact = pc.LookupID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Left Join Staff rv
ON S.reviewerStaffID = rv.StaffID
Where ISNULL(S.isActive,0) = 1 AND S.TerminationDate IS NOT NULL
AND (@StaffID IS NULL OR CharIndex(',' + convert(varchar,S.StaffID) +',' ,  ',' + @StaffID + ',') > 0)
AND (@BusinessUnitID is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnitID + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(S.TerminationDate as date) >= CAST(@StartDate as date) AND CAST(S.TerminationDate as date) <= CAST(@EndDate as date)))
END
GO