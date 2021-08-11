SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[GetMessage] (@MessageID INT) AS

SELECT MessageID, MessageFrom, MessageSubject, MessageBody, IsBodyHTML
FROM [Message]
WHERE MessageID = @MessageID
GO