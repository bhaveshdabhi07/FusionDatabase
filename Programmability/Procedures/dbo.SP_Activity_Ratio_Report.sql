SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Activity_Ratio_Report] (@StartDate datetime,@ToDate datetime,@ReportType as varchar(500),@LocationID nvarchar(max))
as
------------------------------------------------------------------
--Created By	: Freddy Schlechter
--Created Date	: 2020-06-04
--Modified By	:
--Modified Date	:
------------------------------------------------------------------

--DECLARE @StartDate as datetime = '2020-06-01 00:00:00.000'
--DECLARE @EndDate as datetime = '2020-06-30 00:00:00.000'
--DECLARE @ReportType as varchar(20) = 'Graph'

DECLARE @date datetime = @StartDate

IF(@ReportType = 'ActivityDailyRatio')
BEGIN
Select 
MM.Additional3 as [SourceType],
MM.Additional4 as [Source],
MM.Additional2 as [Pigtail],
LL.Value as [ContainerDescription],
LL.Comments as [SerialNumber],
S.Value as [Location],
CAST(Count(*) as float) as [SourceTypeCount],
SUM(CAST(ISNULL(a.TodaysActivity,0) as float)) as [Curries],
SUM(CAST(ISNULL(a.TodaysActivity,0) as float))*37 AS [becuerel],
MAX(CAST(ISNULL(L.Value2,0) as float)) AS [Dvalue],
(CASE WHEN MAX(ISNULL(L.value2,0)) = 0 THEN 0 ELSE SUM(CAST(ISNULL(a.TodaysActivity,0) as float)*37)/MAX(ISNULL(L.value2,0)) END) AS [ADRatio]
From AccMANUFACTURE_MATERIALS MM
LEFT JOIN V_TodaysActivityCalc a on MM.LineID = a.LineID 
Left Join (Select * From Lookup where Class = 'STKAdditional5')  L
ON MM.Additional3 = L.Value
Left Join LinkLookup LL
ON MM.ToContainerID = LL.LinkLookupID
Left Join AccMANUFACTURE M
ON MM.DocID = M.DocID
Left Join Lookup S
ON LL.LinkedTo5 = S.LookupID
Where 
(@StartDate IS NULL OR CAST(MM.Additional12 as date) >= CAST(@StartDate as date))
AND (@ToDate IS NULL OR CAST(MM.Additional12 as date) <= CAST(@ToDate as date))
AND (CharIndex(',' + convert(varchar,LL.LinkedTo5) +',' ,  ',' + @LocationID + ',') > 0)
Group By MM.Additional3,MM.Additional4,MM.Additional2,LL.Value,LL.Comments,S.Value
END


IF(@ReportType = 'ActivityDailyRatioGraph')
BEGIN
CREATE TABLE Cal
(
CalDay datetime
)

WHILE CAST(@date as date) <= CAST(@ToDate as date)
BEGIN
Insert Into Cal
Select @date 
if @date is null
	set @date = DATEADD(DAY, 1, @StartDate)
else
	set @date = DATEADD(DAY,1,@date)
END


Select 
Convert(varchar,CAST(C.CalDay as date),103) as [name],
SUM(CAST(ISNULL(a.TodaysActivity,0) as float)) as [y],
S.Value as [Location]
From Cal C
Left Join AccMANUFACTURE_MATERIALS MM
ON CAST(C.CalDay as date) = CAST(MM.Additional12 as date)
LEFT JOIN V_TodaysActivityCalc a on MM.LineID = a.LineID 
Left Join LinkLookup LL
ON MM.ToContainerID = LL.LinkLookupID
Left Join Lookup S
ON LL.LinkedTo5 = S.LookupID
where (CharIndex(',' + convert(varchar,LL.LinkedTo5) +',' ,  ',' + @LocationID + ',') > 0)
Group By CAST(C.CalDay as date),S.Value

Drop Table Cal
END
GO