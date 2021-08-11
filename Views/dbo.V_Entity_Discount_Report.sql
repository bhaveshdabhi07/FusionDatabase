SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_Entity_Discount_Report] AS

SELECT TOP 1000
CONVERT(VARCHAR, ED.EntityDiscountID) + '#' + CONVERT(VARCHAR(50), NEWID()) AS [ID]
   ,E.Company
   ,CASE
WHEN ISNULL(StockCode, '') = '' THEN 'ALL'
ELSE ISNULL(StockCode, '')
END AS [Stock Code]
   ,CASE
WHEN ISNULL(StockDescription, '') = '' THEN 'ALL'
ELSE ISNULL(StockDescription, '')
END AS [Stock Description]
   ,LStockType.[Value] AS [Stock Type]
   ,LLStockSubType.[Value] AS [Stock Sub Type]
   ,S.Additional1 AS [Stock Additional 1]
   ,S.Additional2 AS [Stock Additional 2]
   ,S.Additional3 AS [Stock Additional 3]
   ,S.Additional4 AS [Stock Additional 4]
   ,LAdd5.[Value] AS [Stock Additional 5]
   ,LAdd6.[Value] AS [Stock Additional 6]
   ,S.Additional7 AS [Stock Additional 7]
   ,S.Additional8 AS [Stock Additional 8]
   ,LAdd9.[Value] AS [Stock Additional 9]
   ,LAdd10.[Value] AS [Stock Additional 10]
   ,DiscountDescription AS [Discount Description]
   ,CONVERT(VARCHAR, CAST(ISNULL(DiscountPercent, 0) AS MONEY), 1) + ' %' AS [Discount]
   ,'R ' + CONVERT(VARCHAR, CAST(ISNULL((SELECT
ISNULL(MAX(ISNULL(ForexDepTotal, CostPriceEx)), 0)
FROM AccStockPrice
WHERE GETDATE() BETWEEN ValidFrom AND ValidTo
AND StockID = S.StockID)
- ((SELECT
ISNULL(MAX(ISNULL(ForexDepTotal, CostPriceEx)), 0)
FROM AccStockPrice
WHERE GETDATE() BETWEEN ValidFrom AND ValidTo
AND StockID = S.StockID)
* ED.DiscountPercent / 100),0) AS MONEY),1) AS [PPD]
   ,CONVERT(VARCHAR, CAST(ISNULL(MinQty, 0) AS MONEY), 1) AS [Min Qty]
   ,'R ' + CONVERT(VARCHAR, CAST((SELECT
ISNULL(MAX(ISNULL(ForexDepTotal, CostPriceEx)), 0)
FROM AccStockPrice
WHERE GETDATE() BETWEEN ValidFrom AND ValidTo
AND StockID = S.StockID)
AS MONEY), 1) AS [Cost Price]
FROM AccEntityDiscount ED
LEFT JOIN Entity E
ON E.EntityID = ED.EntityID
LEFT JOIN AccEntityDiscountStock EDS
ON ED.EntityDiscountID = EDS.EntityDiscountID
LEFT JOIN AccStock S
ON S.stockID = EDS.StockID
LEFT JOIN Lookup LAdd5
ON LAdd5.LookupID = S.Additional5
LEFT JOIN Lookup LAdd6
ON LAdd6.LookupID = S.Additional6
LEFT JOIN Lookup LAdd9
ON LAdd9.LookupID = S.Additional9
LEFT JOIN Lookup LAdd10
ON LAdd10.LookupID = S.Additional10
LEFT JOIN Lookup LStockType
ON LStockType.LookupID = S.StockType
LEFT JOIN LinkLookup LLStockSubType
ON LLStockSubType.LinkLookupID = S.SubTypeID

GO