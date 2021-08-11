SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE  proc [dbo].[DailyStockValuation_Reports] 
@SDate as datetime
,@EDate as datetime
	
	as

SET NOCOUNT ON;



DECLARE @StartDate as datetime
DECLARE @EndDate as datetime 
SET @StartDate =  @Sdate
SET @EndDate = @Edate
SELECT newID(),
LD.Value as [Division],
LL.Value as [Container],
GC.GLCode as [GL Code],
upper(L.Value) as [GL Group],
SC.StockCode as [Code],
SC.StockDescription as [Description],
STK.Barcode,
LT.Value as [Stock Type],
LSB.Value as [Units],
round(sum(CASE WHEN SCV2.AdjustQty > 0 THEN SCV2.AdjustQty ELSE 0 END * isnull(SC.Ratio,0)) ,4)  as [Qty In],
round(sum(CASE WHEN SCV2.AdjustQty < 0 THEN SCV2.AdjustQty ELSE 0 END * isnull(SC.Ratio,0)) ,4)  as [Qty Out],
round(sum(isnull(SCV2.AdjustQty,0) * isnull(SC.Ratio,0)) ,4) as [Nett Movement],
round(sum(isnull(SC.Qty,0)* isnull(SC.Ratio,0)) ,4) as [Qty On Hand],

CASE SC.StockValuationMethod WHEN 1 THEN 'FIFO' WHEN 2 THEN 'LIFO' WHEN 3 THEN 'Average' END as [Method],
cast(convert(varchar,cast(sum(isnull(SC.Qty,0) * isnull(SC.LastUnitPrice,0) + isnull(SC.Qty,0) * isnull(SC.CalculatedUnitCost,0)) as money),1) as Money)as [Total Value]
FROM 
	(
	SELECT SC.StockControlID,SC.DivisionID, SC.AdjustDate, SC.StockID, SC.ContainerID, SC.Ratio,JournalID, SC.DocType, StockCode, StockDescription, 
	SC.Qty,SCV.StockValuationMethod ,SCV.LastUnitPrice,CalculatedUnitCost
	FROM AccStockControl SC
	LEFT JOIN (SELECT StockID, JournalID, StockCode, StockDescription  FROM AccStock) STK
	ON SC.StockID = STK.StockID
	LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
	ON SC.StockControlID = SCV.StockControlID
	/*LEFT JOIN (SELECT Distinct DocID,Doc FROM AccGL) GL
	ON SC.DocType = GL.Doc AND SC.DocID = GL.DocID /* Makes sure that anything ignored by GL reports is also ignored by stock valuation */	
	WHERE  Gl.DocID Is not null
	
	UNION ALL
	
	SELECT null as [StockControlID], GL.DivisionID, GL.DateCompleted, null as [StockID], null as [ContainerID], 1 as [Ratio],GL.JournalID, GL.[Type], null, GL.Doc as [StockDescription], 
	1 as [Qty],	4 as [StockValuationMethod], GL.Dr, -GL.Cr
	FROM AccGL GL   /*Gets GL adjustments to stock GLs in case of opening balances etc.*/
	LEFT JOIN (SELECT Distinct DocID, DocType from AccStockControl ) SC
	ON GL.Doc = SC.DocType and GL.DocID = SC.DocID
	WHERE SC.DocID is null	AND GL.[Type] like 'Asset' and isnull(GL.stockid,0)= 0 and GL.JournalID in (SELECT distinct JournalID FROM AccStock WHERE IsTangible =1)*/
	) SC
LEFT JOIN (SELECT StockID,  SoldBy, JournalID, StockType, Barcode  FROM AccStock) STK
	ON SC.StockID = STK.StockID
LEFT JOIN (SELECT * FROM Lookup) LT
	ON LT.LookupID = STK.StockType 
LEFT JOIN (SELECT * FROM Lookup) LSB
	ON STK.SoldBy = LSB.LookupID 
LEFT JOIN (SELECT * FROM LinkLookup )LL 
	ON SC.ContainerID = LL.LinkLookupID
LEFT JOIN (SELECT * FROM AccStockControlValuation WHERE convert(varchar,AdjustDate,103) BETWEEN convert(Varchar,@StartDate,103) AND convert(Varchar,@EndDate,103) ) SCV2
	ON SC.StockControlID = SCV2.StockControlID
LEFT JOIN Lookup LD 
	on LL.LinkedTo = LD.LookupID 
	--on SC.DivisionID = LD.LookupID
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
	ON SC.JournalID = L.LookupID
LEFT JOIN (SELECT * FROM AccGLCode) GC 
	ON (LD.Lookupid = GC.Divisionid OR GC.Divisionid = 0) and 'ASSET' = upper(GC.GLType) AND SC.JournalID = GC.GLCateGoryID
WHERE SC.AdjustDate <= @EndDate
--{where}
GROUP BY LL.Value, sc.StockCode, sc.StockDescription, LSB.Value,SC.StockValuationMethod,L.Value,LT.Value, STK.Barcode , LD.Value,GC.GLCode 

ORDER BY L.Value,sc.StockCode,LL.Value

-- exec [DailyStockValuation_Reports]  '20151015','20151015'
GO