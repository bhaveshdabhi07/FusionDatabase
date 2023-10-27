SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_DataImport_CustomerContacts]
(
@Company NVARCHAR(255),
@FirstName NVARCHAR(255),
@Surname NVARCHAR(255),
@Title NVARCHAR(255),
@Initials NVARCHAR(255),
@Phone1 NVARCHAR(255),
@Cell NVARCHAR(255),
@Email NVARCHAR(255),
@Fax NVARCHAR(255),
@Notes NVARCHAR(255),
@Gender NVARCHAR(255),
@Inactive BIT,
@IsDefault BIT,
@Division NVARCHAR(255)
)
AS

BEGIN

/*
DECLARE @Company NVARCHAR(255) = 'ImportTool'
DECLARE @FirstName NVARCHAR(255) = 'ITool1'
DECLARE @Surname NVARCHAR(255) = 'surname1'
DECLARE @Title NVARCHAR(255) = 'title1'
DECLARE @Initials NVARCHAR(255) = 'Is'
DECLARE @Phone1 NVARCHAR(255) = '0000123654'
DECLARE @Cell NVARCHAR(255) = '0112547896'
DECLARE @Email NVARCHAR(255) = 'email@test1.com'
DECLARE @Fax NVARCHAR(255) = '0112356840'
DECLARE @Notes NVARCHAR(255) = 'notes1'
DECLARE @Gender NVARCHAR(255) = 'Male'
DECLARE @Inactive BIT = 0
DECLARE @IsDefault BIT = 1
DECLARE @Division NVARCHAR(255) = 'GAU'
*/

--EntityContact

DECLARE @Insert bit = 0

IF(@Company IS NOT NULL AND @FirstName IS NOT NULL AND @Division IS NOT NULL)

BEGIN

INSERT INTO EntityContact(EntityID, FirstName, Surname, Title, Initials, Phone1, Cell, Email, Fax, Notes, DateAdded, DateModified, Gender, InActive, IsDefault)
SELECT TOP 1 
EntityID,
@FirstName, 
@Surname, 
TI.LookupID, 
@Initials, 
@Phone1, 
@Cell, 
@Email, 
@Fax, 
@Notes, 
GETDATE(),
GETDATE(), 
GE.LookupID, 
@Inactive, 
@IsDefault
FROM Entity
LEFT JOIN Lookup TI
	ON TI.[Value] = @Title
	AND TI.Class = 'Title'
LEFT JOIN Lookup GE
	ON TI.[Value] = @Gender
	AND GE.Class = 'Gender'
WHERE Company = @Company
AND @FirstName IS NOT NULL
AND @Company IS NOT NULL

SET @Insert = 1

END


--EntityContactDivision

IF(@Insert = 1)

BEGIN

INSERT INTO EntityContactDivision(EntitycontactID, DivisionID)
SELECT TOP 1
EC.EntityContactID, Div.LookupID
FROM EntityContact EC
LEFT JOIN Lookup Div
	ON Div.[Value] = @Division
	AND Div.Class = 'Divisions'
LEFT JOIN Entity E
	ON E.EntityID = EC.EntityID
WHERE EC.FirstName = @FirstName
AND EC.Surname = @Surname
AND EC.InActive = @Inactive
AND E.Company = @Company

END

END;
GO