SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
create View [dbo].[V_Acc_Stock_Optional] as 

 SELECT StockOptionID,LT.Value as [Type], STK.StockCode as [Code], STK.StockDescription as [Description]
FROM AccStock_Option SO 
LEFT JOIN (SELECT StockID, StockCode, StockDescription, StockType FROM AccStock) STK ON SO.DepStockID = STK.StockID 
LEFT JOIN Lookup LT ON STK.StockType = LT.LookupID 
GO