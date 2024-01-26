SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_CUSTOM_COST_BI_REPORT]

/*/**//**//**//**//**//**//**//**//**//**//**//**//**//**/

	Created By:			Werner Feyerabend
	Created Date:		2023/12/01
	Modified By:	
	Modified Date:	

/**//**//**//**//**//**//**//**//**//**//**//**//**/*/
/*
(
@StockCode nvarchar(128),
@StockType nvarchar(128),
@StockDescription nvarchar(256)
)*/
AS

BEGIN

DECLARE @StockCode nvarchar(128) = 'BNSI'
DECLARE @StockType nvarchar(128) = 'Hardware'
DECLARE @StockDescription nvarchar(256)  = 'Brand new stock item'

SELECT 
	ST.StockID,
	ST.StockCode,
	ST.StockDescription,
	TY.[Value] AS StockType,
	UOM.[Value] AS [Purchased In UOM],
	lastUnitPrice.UnitPurchasePriceEx AS [Most Recent Cost],
	standardCost.CostPriceEx AS [Standard Cost],
	SR.[Actual Average Cost]
FROM AccStock ST
LEFT JOIN Lookup TY
	ON TY.LookupID = ST.StockType
LEFT JOIN Lookup UOM
	ON UOM.LookupID = ST.PurchasedBy
LEFT JOIN (	SELECT 
				recentDate.StockID, 
				MAX(SC.UnitPurchasePriceEx) AS UnitPurchasePriceEx
			FROM(	SELECT 
						StockControlID, 
						StockID, 
						UnitPurchasePriceEx, 
						AdjustDate 
					FROM AccStockControl) SC
			LEFT JOIN(	SELECT 
							StockID, 
							MAX(AdjustDate) AS AdjustDate
						FROM AccStockControl
						WHERE DocType = 'Goods Received Note'
						GROUP BY StockID) recentDate
			ON SC.StockID = recentDate.StockID
			AND SC.AdjustDate = recentDate.AdjustDate
			WHERE SC.StockControlID IS NOT NULL
			GROUP BY recentDate.StockID)lastUnitPrice
ON lastUnitPrice.StockID = ST.StockID
LEFT JOIN (
	SELECT 
		SP.StockId, 
		MAX(SP.CostPriceEx) AS CostPriceEx 
	FROM AccStockPrice SP
	LEFT JOIN (	SELECT 
				StockID, 
				MAX(LastUpdated) AS LastUpdated
			FROM AccStockPrice 
			WHERE (NeverExpire = 1 
			OR GETDATE() BETWEEN ValidFrom AND ValidTo)
			AND LastUpdated IS NOT NULL
			GROUP BY StockId
			) L
	ON L.StockId = SP.StockId
	AND L.LastUpdated = SP.LastUpdated
	WHERE L.stockID IS NOT NULL
	AND CostpriceEx IS NOT NULL
	GROUP BY SP.StockId)standardCost
ON standardCost.StockId = ST.StockID
LEFT JOIN(	SELECT 
				round(sum([Closing Value]) / sum([Closing Qty]), 2) AS [Actual Average Cost], 
				StockID
			FROM(	SELECT
						STK.StockID,
						isnull(SC.Qty,0)* SC.Ratio  as [Closing Qty],
						isnull(CASE WHEN SCV.AdjustQty> 0 THEN SCV.LastUnitPrice * SCV.AdjustQty ELSE - SCV.CalculatedCost END,0) as [Closing Value]
					FROM AccStockControlValuation SCV
					LEFT JOIN AccStockControl SC
					ON SCV.StockControlID = SC.StockControlID
					LEFT JOIN AccStockControlBin AS SCB
					ON SCB.StockControlID = SC.StockControlID
					LEFT JOIN (	SELECT DocID, DocNo, DocType FROM DEBTOR_MASTER
								UNION ALL
								SELECT DocID, DocNo, DocType FROM CREDITOR_MASTER
								UNION ALL
								SELECT DocID, DocNo, DocType FROM EXPENDITURE_MASTER
								UNION ALL
								SELECT DocID, DocNo, DocType FROM ASSEMBLY_MASTER) DM
					ON SCV.DocID = DM.DocID and SCV.DocType  = DM.DocType
					LEFT JOIN (	SELECT 
									StockID, 
									StockCode, 
									StockDescription, 
									JournalID, 
									StockType, 
									SubTypeID, 
									SoldBy, 
									IsSplittable, 
									SplitType, 
									StockValuationMethod 
								FROM 
									AccStock) STK
					ON SCV.Stockid = STK.Stockid) A
			WHERE 
				[Closing Qty] > 0
			GROUP BY 
				[StockID])SR
				ON SR.StockID = ST.StockID
WHERE 
	(ST.StockCode = @StockCode OR @StockCode IS NULL)
	AND	
	(ST.StockDescription = @StockDescription OR @StockDescription IS NULL)
	AND
	(TY.[Value] = @StockType OR @StockType IS NULL)


	--AND lastUnitPrice.UnitPurchasePriceEx IS NOT NULL
	--AND standardCost.CostPriceEx IS NOT NULL
GROUP BY
	ST.StockID,
	ST.StockCode,
	ST.StockDescription,
	TY.[Value],
	UOM.[Value],
	lastUnitPrice.UnitPurchasePriceEx,
	standardCost.CostPriceEx,
	[Actual Average Cost]
ORDER BY 
	StockID

END;
GO