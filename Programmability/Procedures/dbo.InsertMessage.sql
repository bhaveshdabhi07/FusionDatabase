SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[InsertMessage] 
(@To VARCHAR(4000), @From VARCHAR(50), @Subject VARCHAR(50), @Body VARCHAR(1000), @IsBodyHTML BIT)
AS
INSERT INTO Message (MessageTo, MessageFrom, MessageSubject, MessageBody, IsBodyHTML)
VALUES (@To, @From, @Subject, @Body, @IsBodyHTML)
GO