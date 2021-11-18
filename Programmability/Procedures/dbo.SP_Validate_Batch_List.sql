SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Validate_Batch_List]
(
	@DocID bigint,
	@LineID bigint
)
AS 

--------------------------------------
--Created By	:	Freddy
--Created Date	:	17/11/2021
--------------------------------------

--DECLARE @DocID bigint = 42409
--DECLARE @LineID bigint = 53504

Select
	DD.StockCode,
	DD.StockDescription,
	DD.StockBatchID,
	SB.BatchNumber as [BatchNo],
	SB.ExpiryDate,
	DD.QTY
From DEBTOR_DETAIL DD
Left Join AccStockBatch SB
ON DD.StockBatchID = SB.StockBatchID
Where DD.DocID = @DocID ANd DD.LineID = @LineID
GO