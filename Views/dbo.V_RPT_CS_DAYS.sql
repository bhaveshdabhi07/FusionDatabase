SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE VIEW [dbo].[V_RPT_CS_DAYS]
AS
SELECT
	CONVERT(MONEY,(((X.SALES + X.MIN) - ([STOCK ON HAND])) / X.MOULD)) AS [DAYS],
	[SALES] AS [Sales Orders],
	[STOCK ON HAND],
	[MOULD] AS [Moulds],
	ISNULL([SQM],0) AS [Sqm],
	StockCode AS [Stock Code],
	StockDescription AS [Stock Description]
FROM (
SELECT
	SUM(ISNULL(SO.Qty,0)) - SUM(ISNULL(DN.Qty,0)) AS [SALES] ,
	ISNULL(STK.MinReOrderAmt,0) AS [MIN],
	(SUM(ISNULL(MO.Qty,0)) + SUM(ISNULL([Qty In Container],0))) AS [STOCK ON HAND],
	ISNULL(MS.Barcode,1) AS [MOULD],
	SUM(CONVERT(MONEY,STK.DefaultBinName)) AS [SQM],
	MS.StockCode,
	MS.StockDescription
FROM  AccStock STK
CROSS JOIN (SELECT * FROM LinkLookup where class like 'StockContainer') LL
LEFT JOIN Lookup Div
ON LL.LinkedTo = Div.LookupID
LEFT JOIN (SELECT MO.StockID, MO.ContainerID, sum(MO.Qty) as [Qty] FROM AccMANUFACTURE_Output MO
            LEFT JOIN (SELECT DocID, IsComplete,RaisedByDocType FROM AccMANUFACTURE) MM
            ON MO.DocID = MM.DocID
            WHERE isnull(MM.IsComplete,0) = 0
            Group by MO.StockID, MO.ContainerID) MO
ON STK.StockID = MO.StockID AND LL.LinkLookupID = MO.ContainerID
LEFT JOIN (SELECT StockID, ContainerID, Sum(DD.Qty * isnull(DDM.Qty,1)) as [Qty] FROM DEBTOR_DETAIL DD
            LEFT JOIN (SELECT DOCID, DocType, DateCompleted FROM DEBTOR_MASTER where DocStatus <> 'Rejected') DM
            ON DD.DocID = DM.DocID
            LEFT JOIN (SELECT LineID, Qty FROM DEBTOR_DETAIL /*DEBTOR_DETAIL*/) DDM
            ON DD.ComponentOfLineID = DDM.LineID
            WHERE DM.DocType in ('Sales Order', 'Quote')
            AND DM.DateCompleted <= getdate()
            Group by StockID, ContainerID ) SO
ON STK.StockID = SO.StockID AND LL.LinkLookupID = SO.ContainerID
LEFT JOIN (SELECT StockID, ContainerID, Sum(DD.Qty * isnull(DDM.Qty,1)) as [Qty] FROM DEBTOR_DETAIL DD
            LEFT JOIN (SELECT DOCID, DocType, DateCompleted FROM DEBTOR_MASTER where DocStatus <> 'Rejected') DM
            ON DD.DocID = DM.DocID
            LEFT JOIN (SELECT LineID, Qty FROM DEBTOR_DETAIL /*DEBTOR_DETAIL*/) DDM
            ON isnull(DD.ComponentOfLineID,0) = DDM.LineID
            WHERE DM.DocType = 'Dispatch Note'
            AND DM.DateCompleted <= getdate()
            Group by StockID, ContainerID ) DN
ON STK.StockID = DN.StockID AND LL.LinkLookupID = DN.ContainerID  
LEFT JOIN (SELECT StockID,ContainerID, sum(Qty * Ratio) as [Qty In Container] FROM AccStockControl WHERE AdjustDate <= getdate()  Group by StockID,ContainerID) SC
ON STK.StockID = SC.StockID AND LL.LinkLookupID = SC.ContainerID
LEFT JOIN ToolDetails	TD ON TD.StockID = STK.StockID
LEFT JOIN (SELECT StockID,SubTypeID,Barcode,StockCode,StockDescription FROM AccStock) MS ON MS.StockID = TD.LinkedStockID
LEFT JOIN LinkLookup SS ON MS.SubTypeID = SS.LinkLookupID
WHERE SS.class like 'StockSubType' AND SS.Value = 'Mould'
GROUP BY STK.StockId,  STK.StockCode, STK.StockDescription, SoldByToPurchasedByRatio, STK.Fulfillment, STK.LeadTime,STK.MinReOrderAmt,MS.Barcode,MS.StockCode,MS.StockDescription ) X

GO