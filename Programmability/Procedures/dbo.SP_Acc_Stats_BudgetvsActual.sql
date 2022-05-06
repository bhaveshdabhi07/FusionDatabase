SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Acc_Stats_BudgetvsActual]
(
	@StartDate datetime,
	@EndDate datetime,
	@ReportCatID int
)
AS

--DECLARE @StartDate datetime = '2022-03-01'
--DECLARE @EndDate datetime = '2022-05-01'
--DECLARE @ReportCatID int = 292

DECLARE @ReportCat varchar(max) = (Select Value From Lookup where LookupID = @ReportCatID)



DECLARE @Cal as Table
(
	CalDay datetime
)

WHILE @StartDate <= @EndDate
BEGIN
	Insert Into @Cal
	Select
	@StartDate
SET @StartDate = DATEADD(MONTH,1,@StartDate)
END

IF OBJECT_ID(N'tempdb..#Stats', N'U') IS NOT NULL 
BEGIN
	DROP TABLE #Stats
END


CREATE TABLE #Stats
(
	CalDate datetime,
	CalMonthA varchar(100),
	CalMonthB varchar(100),
	CalMonthV varchar(100),
	ReportCat varchar(max),
	[Group] Varchar(max),
	Code varchar(max),
	[Description] varchar(max),
	Budget decimal(18,2),
	Actual decimal(18,2),
	Variance decimal(18,2)
)

Insert Into #Stats (CalDate,ReportCat,[Group], Code, Description)
Select
C.CalDay,
@ReportCat,
L.Value,
ST.Code,
ST.Description
From @Cal C
Cross Join AccStatCode ST
Left Join Lookup L
ON ST.StatGroupID = L.LookupID


Update #Stats
Set CalMonthA = CONVERT(varchar,DATEPART(month,CalDate)) + ' - ' + DATENAME(month,CalDate) + ' Actual',
CalMonthB = CONVERT(varchar,DATEPART(month,CalDate)) + ' - ' + DATENAME(month,CalDate) + ' Budget',
CalMonthV = CONVERT(varchar,DATEPART(month,CalDate)) + ' - ' + DATENAME(month,CalDate) + ' Variance'

Update S
Set Budget = SS.Value
From #Stats S
LEft Join AccStatCode ST
ON S.Code Collate Latin1_General_CI_AS = ST.Code
LEft Join AccStats SS
ON ST.AccStatCodeID = SS.AccStatCodeID
Left Join AccStatBatch SB
ON SS.AccStatBatchID = SB.AccStatBatchID AND SB.ReportCategoryID = @ReportCatID AND SB.[Month] = S.CalDate
Where SB.StatBatchType = 'Budget'

Update S
Set Actual = SS.Value
From #Stats S
LEft Join AccStatCode ST
ON S.Code Collate Latin1_General_CI_AS = ST.Code
LEft Join AccStats SS
ON ST.AccStatCodeID = SS.AccStatCodeID
Left Join AccStatBatch SB
ON SS.AccStatBatchID = SB.AccStatBatchID AND SB.ReportCategoryID = @ReportCatID AND SB.[Month] = S.CalDate
Where SB.StatBatchType = 'Actual'

Update #Stats
Set Variance = Actual - Budget

DECLARE @Bcols as nvarchar(max)
DECLARE @BcolsSUM as nvarchar(max)

DECLARE @Acols as nvarchar(max)
DECLARE @Vcols as nvarchar(max)


DECLARE @Query as nvarchar(max)

SET @Bcols = STUFF((Select ',' + QUOTENAME(CalMonthB) From #Stats Group By CalMonthB FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,'')
set @BcolsSUM = STUFF((Select 
						', ISNULL(ROUND(SUM(' + QUOTENAME(CalMonthB) + '),2),0) as ' + QUOTENAME(CalMonthB)+
						', ISNULL(ROUND(SUM(' + QUOTENAME(CalMonthA) + '),2),0) as ' + QUOTENAME(CalMonthA) +
						', ISNULL(ROUND(SUM(' + QUOTENAME(CalMonthV) + '),2),0) as ' + QUOTENAME(CalMonthV)
						From #Stats 
						Group By CalMonthB, CalMonthA, CalMonthV FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,'')

SET @Acols = STUFF((Select ',' + QUOTENAME(CalMonthA) From #Stats Group By CalMonthA FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,'')
SET @Vcols = STUFF((Select ',' + QUOTENAME(CalMonthV) From #Stats Group By CalMonthV FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,'')




SET @Query = 'Select newID() AS ID,
				[Group],
				[Code],
				[Description], '
				+ @BcolsSUM + '
			From (
			Select 
				*
			From #Stats L ) as X
			Pivot(
				SUM(Budget)
			FOR [CalMonthB] IN (' + @Bcols + ')
			) as B
			Pivot(
				SUM(Actual)
			FOR [CalMonthA] IN (' + @Acols + ')
			) as A
			Pivot(
				SUM(Variance)
			FOR [CalMonthV] IN (' + @Vcols + ')
			) as V
			GROUP BY [Group], [Code], [Description]
			ORDER BY [Group], [Code]'

execute  (@Query)
GO