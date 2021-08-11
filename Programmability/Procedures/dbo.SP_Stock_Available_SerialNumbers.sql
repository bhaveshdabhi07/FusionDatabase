SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Stock_Available_SerialNumbers](@StockID bigint)
AS

-------------------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	2020/06/23
--Modified By	:	
--Modified Date	:	
--Comments		:	
-------------------------------------------
--Test Params
--DECLARE @StockID bigint = 1211


WITH CTE
AS (
Select 
	CONVERT(bigint,SC.StockID) as StockID,
	CONVERT(varchar,AST.StockCode) as StockCode,
	CONVERT(float,SUM(ISNULL(SC.QTY,0))) as QTY,
	CONVERT(varchar,SC.SerialNumber) as SerialNumber,
	CONVERT(varchar,LL.Value) as [Container]
From AccStockControl SC
Left Join AccStock AST
ON SC.StockID = AST.StockID
Left Join LinkLookup LL
ON SC.ContainerId = LL.LinkLookupID
Where AST.RequiresScanning = 1
AND SC.StockID = @StockID
Group By SC.STockID,AST.STockCode,AST.StockDescription,SC.SerialNumber,LL.Value)
Select * From CTE Where QTY = 1
GO