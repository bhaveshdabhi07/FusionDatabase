SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[GetMessages] AS

SELECT MessageID, MessageFrom, MessageSubject, MessageBody, IsBodyHTML
FROM [Message]
GO