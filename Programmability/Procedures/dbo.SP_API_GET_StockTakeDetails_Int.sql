SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_GET_StockTakeDetails_Int]
(
	@DocID bigint
)
as
--Created By	:	Freddy
--Created Date	:	2022-06-23

--DECLARE @DocID bigint = 14

Select
	ST.AccStockTakeID as [LineID],
	ST.DocID as [DocID],
	ST.StockID,
	AST.StockCode,
	AST.StockDescription,
	ST.DivisionID,
	L.Value as [Division],
	ST.ContainerID,
	LL.Value as [Container],
	ST.QtyCaptured,
	ST.QtyOnSystem,
	ST.QtyConfirmed,
	ST.SerialNumber,
	ST.StockBatchID,
	SB.BatchNumber,
	ISNULL(SCV.LastUnitPrice,ISNULL(SCV.CAlculatedUnitCost,ISNULL(SC.UnitPurchasePriceEx,ST.UnitPurchasePriceEx))) as [UnitCost]
From AccStockTake ST
Left Join AccStock AST
ON ST.StockID = AST.StockID
Left Join AccStockControl SC
ON ST.DocID = SC.DocID AND ST.AccStockTakeID = SC.LineID AND SC.DocType = 'Stock Take' AND ST.StockID = SC.StockID
Left Join AccStockControlValuation SCV
ON SC.StockControlID = SCV.StockControlID
Left Join Lookup L
ON ST.DivisionID = L.LookupID
Left Join LinkLookup LL
ON ST.ContainerID = LL.LinkLookupID
Left Join AccStockBatch SB
ON ST.StockBatchID = SB.StockBatchID
Where ST.DocID = @DocID
GO