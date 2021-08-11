SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[InsertBatchItem] 
(@BatchID INT, @MessageID INT, @SMTPClient1ID INT, @SMTPClient2ID INT, 
 @ContactID INT)
AS
INSERT INTO BatchItem (BatchID, MessageID, SMTPClient1ID, SMTPClient2ID,
ContactID, IsSent, IsSuccess)
VALUES (@BatchID, @MessageID, @SMTPClient1ID, @SMTPClient2ID,
@ContactID, 0, 0)
GO