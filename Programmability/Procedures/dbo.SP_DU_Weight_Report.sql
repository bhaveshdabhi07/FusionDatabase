SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_DU_Weight_Report] (@StartDate datetime,@ToDate datetime,@ReportType varchar(20),@LocationID nvarchar(max))
as
------------------------------------------------------------------
--Created By	: Freddy Schlechter
--Created Date	: 2020-06-04
--Modified By	:
--Modified Date	:
------------------------------------------------------------------

--DECLARE @StartDate as datetime = '2020-06-01 00:00:00.000'
--DECLARE @@ToDate as datetime = '2020-06-30 00:00:00.000'
--DECLARE @ReportType as varchar(20) = 'Graph'
DECLARE @date datetime = @StartDate


IF(@ReportType = 'DUWeight')
BEGIN
Select 
	LL.Comments as [ContainerDescription],
	LL.Value as [ProjectorType],
	ISNULL(LL.LinkedTo4,0) as [DUWeight],
	L.Value as [Location]
From LinkLookup LL
Left Join Lookup L
ON LL.LinkedTo5 = L.LookupID
Where LL.Class = 'StockContainer' 
AND (CharIndex(',' + convert(varchar,LL.LinkedTo5) +',' ,  ',' + @LocationID + ',') > 0)

END

IF(@ReportType = 'DUWeightGraph')
BEGIN

CREATE TABLE Cal
(
Select 
	SUM(CAST(ISNULL(LL.LinkedTo4,0) as float)) as [y],
	Convert(varchar,LL.Value) as [name],
	L.Value as [Location]
From LinkLookup LL
Left Join Lookup L
ON LL.LinkedTo5 = L.LookupID
WHERE (CharIndex(',' + convert(varchar,LL.LinkedTo5) +',' ,  ',' + @LocationID + ',') > 0)
Group By LL.Value,L.Value
Drop Table Cal
END
GO