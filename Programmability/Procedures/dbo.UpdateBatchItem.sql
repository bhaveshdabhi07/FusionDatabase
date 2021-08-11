SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[UpdateBatchItem] 
(@BatchItemID INT, @IsSent BIT, @IsSuccess BIT)
AS
UPDATE BatchItem SET IsSent = @IsSent, IsSuccess = @IsSuccess
WHERE BatchItemID = @BatchItemID
GO