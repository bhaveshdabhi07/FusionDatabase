SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_Timesheet_Forecasting] (@StartDate datetime,@EndDate datetime, @CompanyName nvarchar(max),@ProjectName nvarchar(max),@StaffIDs nvarchar(max),@BusinessUnitIDs nvarchar(max),@ProjectStatusIDs nvarchar(max),@SignedIDs nvarchar(max))
AS

-----------------------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	2021-05-27

-----------------------------------------------

--DECLARE @StartDate datetime = '2021-01-01'
--DECLARE @EndDate datetime = '2021-12-26'
--DECLARE @EntityIDs nvarchar(max) = NULL
--DECLARE @ProjectIDs nvarchar(max) = NULL
--DECLARE @StaffIDs nvarchar(max) = NULL --('115,148,173,207,279,363')
--DECLARE @BusinessUnitIDs nvarchar(max) = NULL
--DECLARE @ProjectStatusIDs nvarchar(max) = NULL
--DECLARE @SignedIDs nvarchar(max) = NULL
DECLARE @UtilizationPerc float = 0
set @UtilizationPerc = (select TOP 1 SettingValue from SystemSetting where SettingName = 'TIMESHEET_UTILIZATION_PERCENTAGE')


DECLARE @WorkHours as TABLE
(
	UserID int,
	StaffID int,
	MonNr int,
	Mon varchar(50),
	Hrs float
)

DECLARE @FirstDay as datetime = (Select DATEADD(m, DATEDIFF(m,0,@StartDate),0))
DECLARE @UtilizationDec float = (Select @UtilizationPerc / 100)
DECLARE @cols as nvarchar(max)
DECLARE @colsSUM as nvarchar(max)
DECLARE @Query as nvarchar(max)

DECLARE @StaffTable as TABLE
(
	StaffID int,
	UserId int
)

IF @StaffIDs IS NULL
BEGIN
	Insert Into @StaffTable (StaffID,UserId)
	Select 
		U.StaffID,
		U.UserID
	From Users U
	Left Join Staff S
	ON U.StaffID = S.StaffID
	Where S.isActive = 1
END
ELSE
BEGIN

	Insert Into @StaffTable (StaffID)
	Select
	Item
	From dbo.SplitString(@StaffIDs,',')

	Update @StaffTable
	Set UserId = U.UserID
	From @StaffTable S
	Left Join Users U
	ON S.StaffID = U.StaffID
END


WHILE @FirstDay <= @EndDate
BEGIN
Insert Into @WorkHours
Select 
UserID,
StaffID,
DATEPART(m,@FirstDay),
DATENAME(m,@FirstDay),
dbo.fn_GetWorkHours (UserId,@FirstDay,DATEADD(m,1,DATEADD(d,-1,@FirstDay)))
From @StaffTable
Set @FirstDay = DateAdd(m,1,@FirstDay)
END

IF OBJECT_ID('tempdb..#TempReport') IS NOT NULL
DROP TABLE #TempReport

CREATE TABLE #TempReport
(
	Client varchar(max),
	Project varchar(max),
	ProjectStart varchar(max),
	ProjectEnd varchar(max),
	UserName varchar(max),
	Signed varchar(50),
	[Status] varchar(50),
	StartDate varchar(max),
	EndDate varchar(max),
	BillingType varchar(50),
	QTYResources int,
	Region varchar(500),
	Billing money,
	MonName varchar(50),
	MonthNr int,
	MonthHRS float,
	Utilization decimal(18,2),
	UtilizedHrs float,
	BillingTotal money
)

Insert Into #TempReport
Select
E.Company as [Client],
P.ProjectNum + ' - ' + P.ProjectName as [Project],
CONVERT(varchar,P.DateStart,103) as [ProjectStartDate],
CONVERT(varchar,P.DateEnd,103) as [ProjectEndDate],
U.FirstName + ' ' + U.Surname as [User],
sig.Value as [Signed],
PS.ProjectState as [Status],
CONVERT(varchar,MIN(M.StartDate),103) as [StartDate],
CONVERT(varchar,MAX(M.EndDate),103) as [EndDate],
CASE WHEN RA.IsFixedMonthlyRate = 1 THEN 'FixedMonthly' 
	WHEN RA.IsFixedClientRate = 1 THEN 'FixedClient'
	ELSE 'T&M' END as [BillingType],
1 as [QTYResources],
BUSU.Value as [Region],
CASE WHEN RA.IsFixedClientRate = 1 OR RA.IsFixedMonthlyRate = 1 THEN MAX(RA.RateAmount) ELSE AVG(RA.RateAmount) END AS [Billing],
W.Mon as [MonthName],
W.MonNr as [MonthNr],
W.Hrs as [MonthHRS],
@UtilizationDec as [Utilization%],
W.Hrs * @UtilizationDec as [UtilizedHrs],
CASE WHEN RA.IsFixedClientRate = 1 OR RA.IsFixedMonthlyRate = 1 THEN MAX(RA.RateAmount) ELSE AVG(RA.RateAmount) * (W.Hrs * @UtilizationDec) END  as [TotalBilling]
From @WorkHours W
Left Join (Select * From RateCardAmount Where ISNULL(IsCostToCompany,0) = 0) RA
ON W.StaffID = RA.ConsultantID
Left Join Users U
ON RA.ConsultantID = U.StaffID
Left Join Staff S
ON W.StaffID = S.StaffID
Left Join Modules M
ON RA.ModuleID = M.ModuleID
Left Join Projects P
ON RA.ProjectID = P.ProjectID
Left Join Entity E
ON P.EntityID = E.EntityID
Left Join ProjectState PS
ON P.ProjectStateID = PS.ProjectStateID
Left Join Lookup BUSU
ON S.JobDepartment = BUSU.LookupID
Left Join Lookup sig
ON P.SignedID = sig.LookupID
Where E.EntityId IS NOT NULL
AND @StartDate BETWEEN RA.ValidFrom AND RA.ValidTo
AND (@CompanyName IS NULL OR E.Company LIKE '%' + @CompanyName + '%' OR E.accountnum LIKE '%' + @CompanyName + '%')
AND (@ProjectName IS NULL OR P.ProjectName LIKE '%' + @ProjectName + '%' OR P.ProjectNum LIKE '%' + @ProjectName + '%')
AND (@StaffIDs IS NULL OR CharIndex(',' + convert(varchar,S.StaffID) +',' ,  ',' + @StaffIDs + ',') > 0)
AND (@BusinessUnitIDs IS NULL OR CharIndex(',' + convert(varchar,BUSU.LookupID) +',' ,  ',' + @BusinessUnitIDs + ',') > 0)
AND (@ProjectStatusIDs IS NULL OR CharIndex(',' + convert(varchar,PS.ProjectStateID) +',' ,  ',' + @ProjectStatusIDs + ',') > 0)
AND (@SignedIDs IS NULL OR CharIndex(',' + convert(varchar,P.SignedID) +',' ,  ',' + @SignedIDs + ',') > 0)
Group By E.Company,P.ProjectNum,P.ProjectName,P.DateStart,P.DateEnd,U.FirstName,U.Surname,PS.ProjectState,RA.IsFixedClientRate,RA.IsFixedMonthlyRate,BUSU.Value,W.Mon,W.MonNr,W.Hrs,sig.Value


SET @cols = STUFF((Select ',' + QUOTENAME(MonName) From #TempReport Group By MonName FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,'')
set @colsSUM = STUFF((Select ', ISNULL(ROUND(SUM(' + QUOTENAME(MonName) + '),2),0) as ' + QUOTENAME(MonName)  From #TempReport Group By MonName,MonthNr Order By MonthNr FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,'')
SET @Query = 'Select 
				Client,
				Project,
				ProjectStart,
				ProjectEnd,
				UserName,
				Signed,
				[Status],
				StartDate,
				EndDate,
				BillingType,
				QTYResources,
				Region,
				Billing,
				Utilization,'
				
				+ @colsSUM + '

			From (
			Select 
				*
			From #TempReport ) as X
			Pivot(
			SUM([BillingTotal])
			FOR MonName IN (' + @cols + ')
			) as P
			GROUP BY Client,Project,ProjectStart,ProjectEnd,UserName,Signed,[Status],StartDate,EndDate,BillingType,QTYResources,Region,Billing,Utilization
			--ORDER BY [GL Code] ASC'


execute(@Query)
GO