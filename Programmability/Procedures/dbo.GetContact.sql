SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[GetContact] (@ContactID INT)
AS
Declare @Contacts TABLE
(ContactID INT,
Firstname VARCHAR(50),
Surname VARCHAR(50),
Email VARCHAR(200))

INSERT INTO @Contacts
SELECT ContactID, ContactFirstname, ContactLastname, ContactEmail
FROM Contact
WHERE ContactID = @ContactID

SELECT ContactID, Firstname, Surname, Email
From @Contacts
GO