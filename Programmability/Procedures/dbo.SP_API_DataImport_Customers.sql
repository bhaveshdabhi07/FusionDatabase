SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_DataImport_Customers]
(
-- Entity
@InActive bit,
@Company nvarchar(255),
@LegalName nvarchar(255),
@EntityType nvarchar(255),
@EntityCategory nvarchar(255),
@ABCCat nvarchar(255),
@BusCat nvarchar(255),
@Notes nvarchar(max),
@Switchboard nvarchar(255),
@Fax nvarchar(255),
@URL nvarchar(255),
@Email varchar(100),
@VATnum nvarchar(50),
@VATexemptNum nvarchar(50),
@TaxType nvarchar(50),
@accounttype nvarchar (50),
@compregnum nvarchar(50),
@accountnum nvarchar(50),
@Currency nvarchar(50),
@CreditLimit money,
@PaymentTerms nvarchar(50),
@AccountStatus nvarchar(50),
@VendorNumber nvarchar(50),
@SalesConsultant varchar(255),
@SalesRegion nvarchar(255),
@DateAdded datetime,

-- Entity Division
@Division nvarchar(255),

	-- Physical Address
@PhysicalAddress1 nvarchar(50),
@PhysicalAddress2 nvarchar (255),
@PhysicalAddress3 nvarchar (255),
@PhysicalCity nvarchar (255),
@PhysicalRegion nvarchar (255),
@PhysicalCode nvarchar(50),
@PhysicalCountry nvarchar (255),

	-- Postal Address
@PostalAddress1 nvarchar(50),
@PostalAddress2 nvarchar (255),
@PostalAddress3 nvarchar (255),
@PostalCity nvarchar (255),
@PostalRegion nvarchar (255),
@PostalCode nvarchar(50),
@PostalCountry nvarchar(255)
)
AS

BEGIN

DECLARE @AddressType nvarchar(50) = ''
DECLARE @IsDefault bit = 1
DECLARE @IsValid bit = 1

-- Data Validation


IF(@Company IS NULL OR @Company IN (SELECT Company FROM Entity))
BEGIN	
	SET @IsValid = 0
END

IF(@DateAdded IS NULL)
BEGIN

SET @DateAdded = GETDATE()

END

IF(@InActive IS NULL)
BEGIN
SET @InActive = 0
END

-- Entity

INSERT INTO Entity
(InActive, IsSupplier, Company, LegalName, EntityTypeID, EntityCategoryID, EntityCreatorID, EntityUpdaterID, ABCCatID, BusCatID, Notes, DateAdded, DateModified, Switchboard, Fax, [URL], Email, VATnum, VATexemptNum, TaxTypeID, accounttypeid, compregnum, accountnum, Currency, CreditLimit, PaymentTerms, AccStatID, VendorNumber, SalesConsID, SalesRegionID)
SELECT TOP 1
@InActive,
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
@DateAdded,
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
S.StaffID,
SR.LookupID
FROM Staff S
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
	ON CU.[Value] = @Currency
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
	ON TaxTypeName = @TaxType
WHERE S.FullName = @SalesConsultant
OR S.FullName = @SalesConsultant
AND @Company IS NOT NULL


-- EntityDivision

IF(@IsValid = 1)
BEGIN

INSERT INTO EntityDivision(
EntityID, DivisionID)
SELECT TOP 1
E.EntityID, 
Div.LookupID
FROM Entity E
LEFT JOIN Lookup Div
	ON Div.[Value] = @Division
WHERE Company = @Company

END

-- EntityAddress

IF (@PhysicalAddress1 IS NOT NULL AND @IsValid = 1)

SET @AddressType = 'Physical'

BEGIN

INSERT INTO EntityAddress(
AddressType, Address1, Address2, Address3, City, Region, Code, Country, IsDefault
)
SELECT TOP 1
@AddressType,
@PhysicalAddress1,
@PhysicalAddress2,
@PhysicalAddress3,
@PhysicalCity,
@PhysicalRegion,
@PhysicalCode,
@PhysicalCountry,
@IsDefault

SET @IsDefault = 0

END

SET @AddressType = 'Postal'

IF (@PostalAddress1 IS NOT NULL AND @IsValid = 1)
BEGIN

INSERT INTO EntityAddress(
AddressType, Address1, Address2, Address3, City, Region, Code, Country, IsDefault)
SELECT
@AddressType,
@PostalAddress1,
@PostalAddress2,
@PostalAddress3,
@PostalCity,
@PostalRegion,
@PostalCode,
@PostalCountry,
@IsDefault

END

END;
GO