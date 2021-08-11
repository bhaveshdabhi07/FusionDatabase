SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[GetBatchItem] 
(@BatchID INT)
AS
SELECT BatchItemID, BatchID, MessageID, SMTPClient1ID, SMTPClient1ID,
ContactID, IsSent, IsSuccess
FROM BatchItem
WHERE BatchID = @BatchID AND IsSent = 0 AND IsSuccess = 0
GO