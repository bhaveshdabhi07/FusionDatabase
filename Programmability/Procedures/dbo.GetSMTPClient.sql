SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[GetSMTPClient] (@SMTPClientID INT) AS

SELECT SMTPClientID, SMTPClientName, SMTPClientHost, SMTPClientPort, SMTPClientTimeout,
Username, [Password], EnableSsl, ConstraintsID
FROM SMTPClient
WHERE SMTPClientID = @SMTPClientID
GO