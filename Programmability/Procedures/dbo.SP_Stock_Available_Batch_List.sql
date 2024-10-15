SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Stock_Available_Batch_List] (@StockID int,@TextSearch varchar(200), @ContainerID int, @DateCompleted datetime = NULL)
AS

------------------------------------------------------
--Created By : Freddy Schlechter
--Created Date : 2020/06/19
--Modified By :
--Modified Date :
--Comments :
------------------------------------------------------

--Test Params
/*
DECLARE @StockID bigint = 30
DECLARE @TextSearch varchar(200) = ''
*/
Select @DateCompleted = GETDATE() Where @DateCompleted IS NULL

SELECT SB.StockBatchID,
SB.BatchNumber as [BatchNo],
LSB.Value as [UOM],
cast(sum(Qty * ratio) as float) as [Remaining],
convert(varchar,SB.MAnufacturedDate,111) as [Manufactured],
convert(varchar,SB.BestBeforeDate,111) as [BestBefore],
convert(varchar,SB.ExpiryDate,111) as [Expires]
FROM AccStockControl SC
LEFT JOIN AccStockBatch SB
ON SC.StockBatchID = SB.StockBatchID
LEFT JOIN Lookup LSB
ON SC.SoldBy = LSB.Lookupid
LEFT JOIN (SELECT StockID, Weight FROM AccStock) STK
ON SC.StockID = STK.StockID
where SC.stockid = @StockID
AND SB.BatchNumber like '%' + @TextSearch + '%'
AND isnull(SC.StockBatchID,0) > 0
AND (ISNULL(@ContainerID,0) = 0 OR SC.ContainerID = @ContainerID)
AND SC.AdjustDate <= @DateCompleted
Group By SB.StockBatchID, SC.StockID, SC.StockBatchID,SB.BatchNumber,SB.MAnufacturedDate,SB.BestBeforeDate,SB.ExpiryDate, LSB.Value
Having sum(Qty * ratio) > 0
GO