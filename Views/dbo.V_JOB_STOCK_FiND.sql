SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_JOB_STOCK_FiND]
AS
SELECT S.StockID
	  ,P.StockPriceID
	  ,S.StockCode
	  ,S.StockDescription
	  ,P.CostPriceEx
	  ,P.SellingPriceEx
	  ,P.MinSellingPriceEx
	  ,(ISNULL(P.Markup, 1) - 1) * 100 AS [Markup]
FROM AccStock S
left join AccStockPrice P ON P.StockID = S.StockID
GO