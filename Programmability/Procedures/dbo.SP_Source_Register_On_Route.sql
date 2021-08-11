SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_Source_Register_On_Route] (@StartDate datetime,@ToDate datetime)
as
------------------------------------------------------------------
--Created By	: Freddy Schlechter
--Created Date	: 2020-06-04
--Modified By	:
--Modified Date	:
------------------------------------------------------------------

--DECLARE @StartDate as datetime = '2020-06-01 00:00:00.000'
--DECLARE @ToDate as datetime = '2020-06-30 00:00:00.000'


Select
LL.Comments as [SerialNumber],
MM.StockCode as [ProjectorType],
LL.Value as [ProjectorDescription],
COUNT(*) as [CHNrProjReceivedFrom],
MM.Additional4 as [Pigtail],
MM.Additional3 as [SourceType],
ISNULL(a.TodaysActivity,0) as TodaysActivity
From AccMANUFACTURE_MATERIALS MM
Left JOIN V_TodaysActivityCalc a on MM.LineID = a.LineID
Left Join LinkLookup LL
ON MM.ToContainerID = LL.LinkLookupID
Left Join Lookup L
ON MM.Additional10 = L.LookupID
Where
(@StartDate IS NULL OR CAST(MM.Additional12 as date) >= CAST(@StartDate as date))
AND (@ToDate IS NULL OR CAST(MM.Additional12 as date) <= CAST(@ToDate as date))
AND (L.Value = 'On Route')
Group By LL.Comments,MM.StockCode,LL.Value,MM.Additional4,MM.Additional3,a.TodaysActivity
GO