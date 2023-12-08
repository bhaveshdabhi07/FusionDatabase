SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_DataImport_Customers]
(
-- Entity
		--Required
@Company nvarchar(255),		
@LegalName nvarchar(255),	
@InActive bit,				

@EntityType nvarchar(64),		--Lookup Class 'Type'
@EntityCategory nvarchar(64),	--Lookup Class 'Category'
@BusCat nvarchar(64),			--Lookup Class 'BusCat'
@ABCCat nvarchar(64),			--Lookup Class 'abc'

@Switchboard nvarchar(255),
@Fax nvarchar(255),
@URL nvarchar(255),
@Email varchar(100),
@TaxType nvarchar(64),			--AccTaxType TaxtypeName
@VATnum nvarchar(50),
@VATexemptNum nvarchar(50),
@compregnum nvarchar(50),
@VendorNumber nvarchar(50),
@accountnum nvarchar(50),
@accounttype nvarchar (64),		--Lookup Class 'AccountType'
@PaymentTerms nvarchar(64),		--Lookup Class 'PaymentTerms'
@AccountStatus nvarchar(64),	--Lookup Class 'AccStat'
@CreditLimit money,
@Currency nvarchar(64),			--Lookup Class 'Currency'
@SalesConsultant varchar(64),	--Staff FirstName + ' ' + LastName / FullName
@SalesRegion nvarchar(64),		--Lookup Class 'salesregions'
@DateAdded nvarchar(32),
@Notes nvarchar(256),

-- Entity Division
@Division nvarchar(128),		--Lookup Class 'Divisions'

--EntityAddress
	-- Physical Address
@PhysicalAddress1 nvarchar(255),
@PhysicalAddress2 nvarchar (255),
@PhysicalAddress3 nvarchar (255),
@PhysicalCity nvarchar (255),
@PhysicalRegion nvarchar (255),
@PhysicalCode nvarchar(50),
@PhysicalCountry nvarchar (255),

	-- Postal Address
@PostalAddress1 nvarchar(255),
@PostalAddress2 nvarchar (255),
@PostalAddress3 nvarchar (255),
@PostalCity nvarchar (255),
@PostalRegion nvarchar (255),
@PostalCode nvarchar(50),
@PostalCountry nvarchar(255)
)
AS

BEGIN

DECLARE @EntityID int
DECLARE @DivisionID int = (SELECT LookupID FROM Lookup WHERE [Value] = @Division AND Class = 'Divisions')
DECLARE @IsDefaultAddress bit = 1
DECLARE @AddressType nvarchar(8) = 'Physical'


-- Lookup Inserts

IF(@EntityType NOT IN(SELECT [Value] FROM Lookup WHERE Class = 'Type') AND @EntityType IS NOT NULL)
BEGIN

INSERT INTO Lookup([Value], Class, IsAllDiv, IsOnlineLookup, IsDefault)
SELECT
@EntityType, 'Type', 1, 1, 0

END


IF(@EntityCategory NOT IN(SELECT [Value] FROM Lookup WHERE Class = 'Category') AND @EntityCategory IS NOT NULL)
BEGIN

INSERT INTO Lookup([Value], Class, IsAllDiv, IsOnlineLookup, IsDefault)
SELECT
@EntityCategory, 'Category', 1, 1, 0

END


IF(@ABCCat NOT IN(SELECT [Value] FROM Lookup WHERE Class = 'ABC') AND @ABCCat IS NOT NULL)
BEGIN

INSERT INTO Lookup([Value], Class, IsAllDiv, IsOnlineLookup, IsDefault)
SELECT
@ABCCat, 'ABC', 1, 1, 0

END


IF(@BusCat NOT IN(SELECT [Value] FROM Lookup WHERE Class = 'BusCat') AND @BusCat IS NOT NULL)
BEGIN

INSERT INTO Lookup([Value], Class, IsAllDiv, IsOnlineLookup, IsDefault)
SELECT
@BusCat, 'BusCat', 1, 1, 0

END


IF(@accounttype NOT IN(SELECT [Value] FROM Lookup WHERE Class = 'AccountType') AND @accounttype IS NOT NULL)
BEGIN

INSERT INTO Lookup([Value], Class, IsAllDiv, IsOnlineLookup, IsDefault)
SELECT
@accounttype, 'AccountType', 1, 1, 0

END


IF(@PaymentTerms NOT IN(SELECT [Value] FROM Lookup WHERE Class = 'PaymentTerms') AND @PaymentTerms IS NOT NULL)
BEGIN

INSERT INTO Lookup([Value], Class, IsAllDiv, IsOnlineLookup, IsDefault)
SELECT
@PaymentTerms, 'PaymentTerms', 1, 1, 0

END


IF(@AccountStatus NOT IN(SELECT [Value] FROM Lookup WHERE Class = 'AccStat') AND @AccountStatus IS NOT NULL)
BEGIN

INSERT INTO Lookup([Value], Class, IsAllDiv, IsOnlineLookup, IsDefault)
SELECT
@AccountStatus, 'AccStat', 1, 1, 0

END

	
IF(@SalesRegion NOT IN(SELECT [Value] FROM Lookup WHERE Class = 'SalesRegions') AND @SalesRegion IS NOT NULL)
BEGIN

INSERT INTO Lookup([Value], Class, IsAllDiv, IsOnlineLookup, IsDefault)
SELECT
@SalesRegion, 'SalesRegions', 1, 1, 0

END


-- Entity

INSERT INTO Entity
(InActive, IsSupplier, Company, LegalName, EntityTypeID, EntityCategoryID, EntityCreatorID, EntityUpdaterID, ABCCatID, BusCatID, Notes, DateAdded, DateModified, Switchboard, Fax, [URL], Email, VATnum, VATexemptNum, TaxTypeID, accounttypeid, compregnum, accountnum, Currency, CreditLimit, PaymentTerms, AccStatID, VendorNumber, SalesConsID, SalesRegionID)
SELECT TOP 1
ISNULL(@InActive, 0),
0,
@Company,
@LegalName,
ET.LookupID,
EC.LookupID, 
ISNULL((SELECT TOP 1 StaffID FROM Staff WHERE Firstname = 'Admin'), (SELECT TOP 1 StaffID FROM Staff)) AS EntityCreatorID,
ISNULL((SELECT TOP 1 StaffID FROM Staff WHERE Firstname = 'Admin'), (SELECT TOP 1 StaffID FROM Staff)) AS EntityUpdaterID,
ABC.LookupID,
BC.LookupID, 
@Notes,
ISNULL(TRY_CONVERT(DATETIME, @DateAdded), GETDATE()),
GETDATE(),
@Switchboard,
@Fax,
@URL,
@Email,
@VATnum,
@VATexemptNum,
TT.TaxTypeID,
AC.LookupID,
@compregnum, 
@accountnum,
CU.LookupID,
@CreditLimit,
PT.LookupID,
ACS.LookupID, 
@VendorNumber,
(SELECT TOP 1 StaffID FROM Staff WHERE FullName = @SalesConsultant OR CONCAT(Firstname, ' ', Surname) = @SalesConsultant),
SR.LookupID
FROM Entity
LEFT JOIN Lookup ET
	ON ET.[Value] = @EntityType
	AND ET.Class = 'Type'
LEFT JOIN Lookup EC
	ON EC.[Value] = @EntityCategory
	AND EC.Class = 'Category'
LEFT JOIN Lookup ABC
	ON ABC.[Value] = @ABCCat
	AND ABC.Class = 'abc'
LEFT JOIN Lookup BC
	ON BC.[Value] = @BusCat
	AND BC.Class = 'BusCat'
LEFT JOIN Lookup AC
	ON AC.[Value] = @accounttype
	AND AC.Class = 'AccountType'
LEFT JOIN Lookup CU
	ON CU.[Value] = ISNULL(@Currency, ISNULL((SELECT TOP 1 [Value] FROM Lookup WHERE Class = 'Currency' AND [Value] = 'ZAR'), 
						(SELECT TOP 1 [Value] FROM Lookup WHERE Class = 'Currency')))
	AND CU.Class = 'Currency'
LEFT JOIN Lookup PT
	ON PT.[Value] = @PaymentTerms
	AND PT.Class = 'PaymentTerms'
LEFT JOIN Lookup ACS
	ON ACS.[Value] = @accountstatus
	AND ACS.Class = 'AccStat'	
LEFT JOIN Lookup SR
	ON SR.[Value] = @SalesRegion
	AND SR.Class = 'SalesRegions'
LEFT JOIN AccTaxType TT
	ON TT.TaxTypeName = @TaxType
WHERE
@Company <> ISNULL((SELECT TOP 1 Company FROM Entity WHERE Company = @Company AND IsSupplier = 0), ' ')
AND @accountnum <> ISNULL((SELECT TOP 1 accountnum FROM Entity WHERE accountnum = @accountnum AND IsSupplier = 0), ' ')
AND @Company IS NOT NULL


--EntityDivision

SET @EntityID = (SELECT MAX(EntityID) FROM Entity WHERE Company = @Company AND IsSupplier = 0)


INSERT INTO EntityDivision(
EntityID, DivisionID)
SELECT TOP 1
@EntityID,
@DivisionID
WHERE @EntityID IS NOT NULL
AND @DivisionID IS NOT NULL
AND NOT EXISTS(SELECT TOP 1 EntityID FROM EntityDivision WHERE EntityID = @EntityID AND DivisionID = @DivisionID)


-- EntityAddress

SET @AddressType = 'Physical'

INSERT INTO EntityAddress(EntityID, AddressType, Address1, Address2, Address3, City, Region, Code, Country, IsDefault
)
SELECT TOP 1
@EntityID,
@AddressType,
@PhysicalAddress1,
@PhysicalAddress2,
@PhysicalAddress3,
@PhysicalCity,
@PhysicalRegion,
@PhysicalCode,
@PhysicalCountry,
@IsDefaultAddress
WHERE @PhysicalAddress1 IS NOT NULL
AND NOT EXISTS (SELECT TOP 1 EntityID FROM EntityAddress EA WHERE EA.AddressType = 'Physical' AND EA.EntityID = @EntityID)


SET @AddressType = 'Postal'
SET @IsDefaultAddress = CASE WHEN @PhysicalAddress1 IS NOT NULL THEN 0 ELSE 1 END


INSERT INTO EntityAddress(EntityID, AddressType, Address1, Address2, Address3, City, Region, Code, Country, IsDefault)
SELECT TOP 1
@EntityID,
@AddressType,
@PostalAddress1,
@PostalAddress2,
@PostalAddress3,
@PostalCity,
@PostalRegion,
@PostalCode,
@PostalCountry,
@IsDefaultAddress
WHERE @PostalAddress1 IS NOT NULL 
AND NOT EXISTS (SELECT TOP 1 EntityID FROM EntityAddress EA WHERE EA.AddressType = 'Postal' AND EA.EntityID = @EntityID)


END;
GO