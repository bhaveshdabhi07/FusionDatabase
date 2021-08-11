SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[GetMaterialCost] (@StockID INT)  
RETURNS MONEY AS  
BEGIN

Declare @total MONEY
DECLARE @Table TABLE (MaterialCost MONEY)

INSERT INTO @Table (MaterialCost)
SELECT
ISNULL((ISNULL(costPriceEx, 0) / ISNULL(SoldbytoPurchasedByRatio, 1)), 0) * ROUND(ISNULL(Wastage, 1) * ROUND(depsellingqty, 5) /
CASE
WHEN ISNULL(Dep.Strength, 100) / 100 = 0 THEN 1
ELSE ISNULL(Dep.Strength, 100) / 100
END, 5) AS [MaterialCost]
FROM AccStock_Dep Dep
LEFT JOIN (SELECT
StockID
   ,StockCode
   ,StockDescription
   ,SoldbytoPurchasedByRatio
   ,SoldBy
   ,Weight
FROM AccSTOCK) STK
ON Dep.DepStockID = STK.StockID
LEFT JOIN (SELECT
MAX(CostPriceEx) AS [CostPriceEx]
   ,StockID
   ,PriceCategoryID
FROM AccStockPrice
WHERE GETDATE() BETWEEN ValidFrom AND ValidTo
GROUP BY StockID
,PriceCategoryID) STKP
ON STK.StockID = STKP.StockID
AND DEP.PriceCategoryID = STKP.PriceCategoryID
WHERE Pristockid = @StockID

UNION ALL

SELECT
-1 * ISNULL((ISNULL(costPriceEx, 0) / ISNULL(SoldbytoPurchasedByRatio, 1)), 0) * ROUND(ROUND(DepByProductQty, 5), 5) AS [MaterialCost]
FROM AccStock_ByProduct Dep
LEFT JOIN (SELECT
StockID
   ,StockCode
   ,StockDescription
   ,SoldbytoPurchasedByRatio
   ,SoldBy
   ,Weight
FROM AccSTOCK) STK
ON Dep.DepStockID = STK.StockID
LEFT JOIN (SELECT
MAX(CostPriceEx) AS [CostPriceEx]
   ,StockID
   ,PriceCategoryID
FROM AccStockPrice
WHERE GETDATE() BETWEEN ValidFrom AND ValidTo
GROUP BY StockID
,PriceCategoryID) STKP
ON STK.StockID = STKP.StockID
AND DEP.PriceCategoryID = STKP.PriceCategoryID
WHERE Pristockid = @StockID
AND ISNULL(DeductFromLandedCost, 0) = 1

SET @total = (SELECT
SUM(ISNULL(MaterialCost, 0)) AS [MaterialCost]
FROM @Table)

Return @total
END
GO