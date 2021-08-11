SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_Source_Register_Ship_To_Customer] (@StartDate datetime,@ToDate datetime)
as
------------------------------------------------------------------
--Created By	: Bhavesh Dabhi
--Created Date	: 2020-06-25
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
ON MM.Additional9 = L.LookupID
Where (@StartDate IS NULL OR CAST(MM.Additional12 as date) >= CAST(@StartDate as date))
AND (@ToDate IS NULL OR CAST(MM.Additional12 as date) <= CAST(@ToDate as date))
AND ISNULL(MM.IsShipToCustomer,0) = 1
Group By LL.Comments,MM.StockCode,LL.Value,MM.Additional4,MM.Additional3,a.TodaysActivity
GO