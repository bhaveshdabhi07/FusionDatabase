SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_DELETE_MESSAGING]
@ID as INT,
@Type as NVARCHAR(MAX)
AS
BEGIN
	IF(@Type = 'M')
	BEGIN
		delete from Messaging where MessagingID = @ID
	END
	ELSE
	BEGIN
		delete from Messaging_Archive where MessagingID = @ID
	END
END
GO