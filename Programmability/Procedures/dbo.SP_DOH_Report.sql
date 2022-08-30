SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_DOH_Report] (@StartDate datetime,@ToDate datetime,@LocationID nvarchar(max))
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
logs.Date,
MM.Additional3 as [SourceType],
ISNULL(a.TodaysActivity,0) as TodaysActivity,
'Gbq' as Measurement,
MM.Additional4 as [SourceSerialNumber],
LL.Comments as [SerialNumber],
(CASE WHEN MM.Additional3 LIKE 'CO%' OR MM.Additional3 LIKE 'CS%' THEN 'Measure and Control' 
WHEN MM.Additional3 LIKE 'Ir%' OR MM.Additional3 LIKE 'SE%' THEN 'Industrial Radiography' ELSE '' END) as [Use],
e.Company as AcquiredFrom,
e.VendorNumber,
L.Value as Location,
ISNULL((select Country from EntityAddress where EntityID = e.EntityID AND AddressType = 'Physical'),(select Country from EntityAddress where EntityID = e.EntityID AND AddressType = 'Postal')) as Country,
s.Company as ShippedTo
From AccMANUFACTURE_MATERIALS MM
JOIN (SELECT *
FROM (
SELECT ROW_NUMBER()
OVER(PARTITION BY LineID
ORDER BY IsotopLogID DESC) AS StRank, *
FROM IsotopMovementLog) n
WHERE StRank = 1)logs ON MM.LineID = logs.LineID
Left JOIN V_TodaysActivityCalc a on MM.LineID = a.LineID
Left Join LinkLookup LL
ON MM.ToContainerID = LL.LinkLookupID
Left Join Lookup L
ON MM.Additional9 = L.LookupID
Left Join Entity e on MM.EntityID = e.EntityID
Left Join Entity s on MM.SupplierID = s.EntityID
Where (@StartDate IS NULL OR CAST(logs.Date as date) >= CAST(@StartDate as date))
AND (@ToDate IS NULL OR CAST(logs.Date as date) <= CAST(@ToDate as date))
AND (@LocationID IS NULL OR CharIndex(',' + convert(varchar,logs.LocationID) +',' ,  ',' + @LocationID + ',') > 0)
GO