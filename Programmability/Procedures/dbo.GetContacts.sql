SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[GetContacts]
AS

SELECT ContactID, ContactFirstname, ContactLastname, ContactEmail
FROM Contact
GO