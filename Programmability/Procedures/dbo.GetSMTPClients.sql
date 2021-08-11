SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[GetSMTPClients] AS

SELECT SMTPClientID, SMTPClientName, SMTPClientHost, SMTPClientPort, SMTPClientTimeout,
Username, Password, EnableSsl, ConstraintsID
FROM SMTPClient
GO