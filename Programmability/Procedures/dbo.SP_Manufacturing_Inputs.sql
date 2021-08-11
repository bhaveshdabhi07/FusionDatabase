SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE Procedure [dbo].[SP_Manufacturing_Inputs] (@StockManufSchedID bigint)
as

--Created by	:	Hal Fynn
--Created date	:	2017/07/06 17:59
--Last modified	:	2017/10/27 15:09


--Get original list of inputs
SELECT 
STK.StockID as [StockID],
MM.DocID,
'Manufacturing' as [DocType],
MM.LineID,
STK.PurchasedBy, 
STK.SoldBy ,
STK.SoldByToPurchasedByRatio as [Ratio],
MM.ToContainerID as [ContainerID],
LLC.LinkedTo as [DivisionID],
M.ProjectID,
MM.StockCode as [Code],
MM.StockDescription as [Description],
null as [BatchNumber],
null as [SerialNumber],
(CASE WHEN STK.IsSplittable = 1 THEN isnull(MM.SplitQty ,0) ELSE null END) as [Qty],
(CASE WHEN STK.IsSplittable = 1 THEN isnull(MM.SplitLength ,0)  ELSE null END) as [Length], 
(CASE WHEN STK.IsSplittable = 1 THEN isnull(MM.SplitWidth ,0)  ELSE null END) as [Width], 
(CASE WHEN STK.IsSplittable = 1 THEN isnull(MM.SplitHeight ,0)  ELSE null END) as [Height], 
CASE WHEN STK.IsSplittable = 1 THEN
	convert(varchar,round(isnull(MM.[SplitLength],0) ,4)) +'m x ' + convert(varchar,round(isnull(MM.SplitWidth,0),4)) + 'm x ' + convert(varchar,round(isnull(MM.SplitHeight,0),4))   +'m'
ELSE '' END as [Dimensions],
Convert(varchar,MM.Qty) + ' ' + l.value as [TotalQtyRequired],
Convert(varchar,isnull(SCU.USed,0)) + ' ' + l.value as [Allocated] 
FROM AccMANUFACTURE_SCHEDULE MPS
LEFT JOIN AccMANUFACTURE_PROCESS MP
	ON MPS.StockManufTypeID = MP.StockManufTypeID
LEFT JOIN ( SELECT * FROM AccMANUFACTURE_MATERIALS) MM
	ON isnull(MM.ComponentOfLineID,0) = MP.MaterialLineID
LEFT JOIN (SELECT DocID, ProjectID FROM AccMANUFACTURE ) M
	ON MM.DocID = M.DocID 
LEFT JOIN (SELECT StockID, PurchasedBy, SoldBy, IsSplittable, SplitType, SoldByToPurchasedByRatio   FROM AccStock) STK
	ON MM.StockID = STK.StockID
LEFT JOIN Lookup L
	ON STK.SoldBy = L.Lookupid
LEFT JOIN ( SELECT DocID, LineID, StockID, - sum(qty * Ratio) as [Used]
			FROM AccStockControl 
			WHERE DocType = 'Manufacturing' AND qty < 0 GROUP BY DocID, LineID, StockID) SCU
	ON MM.LineID = SCU.LineID AND MP.DocID = SCU.DocID
LEFT JOIN LinkLookup LLC
	ON MM.ToContainerID = LLC.LinkLookupID 
WHERE MPS.StockManufTypeID = @StockManufSchedID
AND isnull(SCU.USed,0) < isnull(MM.Qty,0)

UNION ALL

--Get list of inputs already allocated
SELECT 
STK.StockID as [StockID],
MM.DocID,
'Manufacturing' as [DocType],
MM.LineID,
STK.PurchasedBy, 
STK.SoldBy ,
STK.SoldByToPurchasedByRatio as [Ratio],
MM.ToContainerID as [ContainerID],
LLC.LinkedTo as [DivisionID],
M.ProjectID,
MM.StockCode as [Code],
MM.StockDescription as [Description],
SB.BatchNumber,
SCU.SerialNumber,
(CASE WHEN STK.IsSplittable = 1 THEN isnull(MM.SplitQty ,0) ELSE null END) as [Qty],
(CASE WHEN STK.IsSplittable = 1 THEN isnull(MM.SplitLength ,0)  ELSE null END) as [Length], 
(CASE WHEN STK.IsSplittable = 1 THEN isnull(MM.SplitWidth ,0)  ELSE null END) as [Width], 
(CASE WHEN STK.IsSplittable = 1 THEN isnull(MM.SplitHeight ,0)  ELSE null END) as [Height], 
CASE WHEN STK.IsSplittable = 1 THEN
	convert(varchar,round(isnull(MM.[SplitLength],0) ,4)) +'m x ' + convert(varchar,round(isnull(MM.SplitWidth,0),4)) + 'm x ' + convert(varchar,round(isnull(MM.SplitHeight,0),4))   +'m'
ELSE '' END as [Dimensions],
null as [TotalQtyRequired],
Convert(varchar,/*MM.Qty*/ + isnull(SCU.USed,0)) + ' ' + l.value as [Allocated] 
FROM AccMANUFACTURE_SCHEDULE MPS
LEFT JOIN AccMANUFACTURE_PROCESS MP
	ON MPS.StockManufTypeID = MP.StockManufTypeID
LEFT JOIN ( SELECT * FROM AccMANUFACTURE_MATERIALS) MM
	ON isnull(MM.ComponentOfLineID,0) = MP.MaterialLineID
LEFT JOIN (SELECT DocID, ProjectID FROM AccMANUFACTURE ) M
	ON MM.DocID = M.DocID 
LEFT JOIN (SELECT StockID, PurchasedBy, SoldBy, IsSplittable, SoldByToPurchasedByRatio   FROM AccStock) STK
	ON MM.StockID = STK.StockID
LEFT JOIN Lookup L
	ON STK.SoldBy = L.Lookupid
LEFT JOIN ( SELECT DocID, LineID, StockID, - sum(qty * Ratio) as [Used], StockBatchID, isnull(SerialNumber,'') as [SerialNumber], ContainerID
			FROM AccStockControl 
			WHERE DocType = 'Manufacturing' AND qty < 0 GROUP BY DocID, LineID, StockID, StockBatchID, ContainerID, isnull(SerialNumber,'')) SCU
	ON MM.LineID = SCU.LineID AND MP.DocID = SCU.DocID
LEFT JOIN (SELECT * FROM AccStockBatch) SB
	ON SCU.StockBatchID = SB.StockBatchID
LEFT JOIN LinkLookup LLC
	ON SCU.ContainerID = LLC.LinkLookupID 
WHERE MPS.StockManufTypeID = @StockManufSchedID
AND SCU.LineID is not null


ORDER BY StockCode,BatchNumber ,SerialNumber
GO