SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_DU_Weight_Report] (@StartDate datetime,@ToDate datetime,@ReportType varchar(20),@LocationID nvarchar(max))
as
------------------------------------------------------------------
--Created By : Freddy Schlechter
--Created Date : 2020-06-04
--Modified By : 2021-10-04
--Modified Date : dylan
------------------------------------------------------------------


--DECLARE @StartDate as datetime = '2021-08-27 00:00:00.000'
--DECLARE @ToDate as datetime = '2021-08-27 23:00:00.000'
--DECLARE @ReportType as varchar(20) = 'DUWeightGraph'
--DECLARE @LocationID nvarchar(MAX) = '2400'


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
    SUM(CAST(ISNULL(LL.LinkedTo4,0) as float)) as [y],
    Convert(varchar,CAST(C.CalDay as date),103) as [name],
    L.Value as [Location]
From Cal C
Left Join AccMANUFACTURE_MATERIALS MM
    ON C.CalDay = CAST(MM.Additional12 as date)
Left Join LinkLookup LL
    ON MM.ToContainerID = LL.LinkLookupID
Left Join Lookup L
    ON LL.LinkedTo5 = L.LookupID
WHERE (CharIndex(',' + convert(varchar,LL.LinkedTo5) +',' ,  ',' + @LocationID + ',') > 0)
Group By CAST(C.CalDay as date),L.Value

Drop Table Cal

END
GO