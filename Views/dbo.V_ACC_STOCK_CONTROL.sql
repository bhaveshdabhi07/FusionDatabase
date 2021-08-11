SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_ACC_STOCK_CONTROL]
AS
SELECT StockID, round(Sum(qty * Ratio),4) as [Qty],ContainerID
FROM ACCStockControl
Group by StockID,Containerid
GO