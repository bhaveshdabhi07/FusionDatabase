SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_RTP_StockValuation]
AS

SELECT
	LL.Value as [Container],
	upper(L.Value) as [GL Group],
	STK.StockCode as [Code],
	STK.StockDescription as [Description],
	LT.Value as [Stock Type],
	LSB.Value as [Units],
	cast(sum(CASE WHEN SCV2.AdjustQty > 0 THEN SCV2.AdjustQty ELSE 0 END * isnull(SC.Ratio,0)) as money) as [Qty In],
	cast(sum(CASE WHEN SCV2.AdjustQty < 0 THEN SCV2.AdjustQty ELSE 0 END * isnull(SC.Ratio,0)) as money) as [Qty Out],
	cast(sum(isnull(SCV2.AdjustQty,0) * isnull(SC.Ratio,0)) as money) as [Nett Movement],
	cast(sum(isnull(SCV.AdjustQty,0)* isnull(SC.Ratio,0)) as money) as [Qty On Hand],
	CASE SCV.StockValuationMethod WHEN 1 THEN 'FIFO' WHEN 2 THEN 'LIFO' WHEN 3 THEN 'Average' END as [Method],
	cast(sum(isnull(SCV.AdjustQty,0) * isnull(SCV.LastUnitPrice,0) + isnull(SCV.AdjustQty,0) * isnull(SCV.CalculatedUnitCost,0)) as money) as [Total Value]
FROM AccStockControl SC
LEFT JOIN (SELECT StockID, StockCode, StockDescription, SoldBy, JournalID, StockType FROM AccStock) STK
	ON SC.StockID = STK.StockID
LEFT JOIN (SELECT * FROM Lookup) LT
	ON LT.LookupID = STK.StockType 
LEFT JOIN (SELECT * FROM Lookup) LSB
	ON STK.SoldBy = LSB.LookupID 
LEFT JOIN (SELECT * FROM LinkLookup )LL 
	ON SC.ContainerID = LL.LinkLookupID
LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
	ON SC.StockControlID = SCV.StockControlID
LEFT JOIN (SELECT * FROM AccStockControlValuation WHERE AdjustDate BETWEEN '2000/01/01 00:00:00' AND GETDATE()) SCV2
	ON SC.StockControlID = SCV2.StockControlID
LEFT JOIN (SELECT LookupID, Value 
		FROM Lookup 
		where class like 'JournalType' 
		UNION ALL
		SELECT -1, 'ACCOUNTS RECEIVABLE'
		UNION ALL
		SELECT -2, 'OUTPUT VAT CONTROL' 
		UNION ALL
		SELECT -3, 'COST OF SALES' 
		UNION ALL
		SELECT -4, 'INVENTORY' 
		UNION ALL
		SELECT -5, 'INPUT VAT CONTROL' 
		UNION ALL
		SELECT -6, 'BANK' 
		UNION ALL
		SELECT -8, 'FOREIGN EXCHANGE' 
		UNION ALL
		SELECT -9, 'ACCOUNTS PAYABLE' 
		UNION ALL
		SELECT -10, 'UN-RECEIVED INVENTORY' 
		UNION ALL
		SELECT -11, 'PREPAID EXPENSE' 
		UNION ALL
		SELECT -12, 'CAPITAL' 
		UNION ALL
		SELECT -13, 'INVENTORY ADJUSTMENT' 
		UNION ALL
		SELECT -14, 'CAPITAL INPUT VAT CONTROL' 
		UNION ALL
		SELECT -15, 'CAPITAL OUTPUT VAT CONTROL' 
		UNION ALL
		SELECT -16, 'DISCOUNT ALLOWED' 
		UNION ALL
		SELECT -17, 'DISCOUNT RECEIVED' 
		UNION ALL
		SELECT -18, 'OPENING BALANCE' 
		) L 
	ON STK.JournalID = L.LookupID
WHERE SC.AdjustDate <= GETDATE()
 --AND  (isnull(SC.ContainerID,0) in (0,3610))  AND  (isnull(STK.StockType,0) in (0,13990,13962,13969,13960,13973,13965,13963,13966,13964,13976,13956,13959,13967,13968,13978,13979,13974,13970,13975,13958,13971,13972,13977,13961))  
GROUP BY LL.Value, STK.StockCode, STK.StockDescription, LSB.Value,SCV.StockValuationMethod,L.Value,LT.Value--, SC.AdjustDate
--ORDER BY L.Value,STK.StockCode,LL.Value
GO