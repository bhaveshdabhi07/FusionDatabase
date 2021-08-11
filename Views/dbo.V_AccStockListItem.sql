SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_AccStockListItem]
AS
SELECT StockID,   StockDescription , StockType 
FROM  AccStock 
 

GO