SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[GetBatch] (@BatchID INT) AS

SELECT BatchID, BatchName, BatchClient1ID, BatchClient2ID, BatchMessageID, BatchRecipsPerMessage,
ContactSourceInfoID, SuspendOnQuotaReached,
CancelOnQuotaReached, UseSecondaryClient, UseMailMerging
FROM Batch
WHERE BatchID = @BatchID
GO