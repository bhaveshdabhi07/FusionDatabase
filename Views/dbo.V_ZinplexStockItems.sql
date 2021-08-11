SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_ZinplexStockItems]
AS
SELECT
	S.StockID
	,StockCode
	,StockDescription
	,P.DivisionID
	,P.CostPriceEx
	,P.SellingPriceEx
	,P.SupplierID
	,P.PriceCategoryID
	,P.Markup
	,P.ValidFrom
	,P.ValidTo
FROM AccStock S
LEFT JOIN AccStockPrice P ON P.StockID = S.StockID
GO