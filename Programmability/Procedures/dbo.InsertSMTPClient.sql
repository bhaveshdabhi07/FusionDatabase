SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[InsertSMTPClient] 
(@Name VARCHAR(50), @Host VARCHAR(50), @Port VARCHAR(50),
@Timeout VARCHAR(50), @Username VARCHAR(50), @Password VARCHAR(50), @EnableSsl BIT, 
@ConstraintsID INT)
AS
INSERT INTO SMTPClient (SMTPClientName, SMTPClientHost, SMTPClientPort, SMTPClientTimeout, 
Username, Password, EnableSsl, ConstraintsID)
VALUES (@Name, @Host, @Port, @Timeout, @Username, @Password, @EnableSsl, @ConstraintsID)
GO