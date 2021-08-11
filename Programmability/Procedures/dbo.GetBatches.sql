SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[GetBatches] AS

SELECT BatchID, BatchName, BatchClient1ID, BatchClient2ID, BatchMessageID, BatchRecipsPerMessage
FROM Batch
GO