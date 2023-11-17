SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_DataImport_Resources]
(
@StockCode VARCHAR(128),
@StockDescription VARCHAR(256),
@StockType VARCHAR(64),
@DefaultContainer VARCHAR(64),
@DefaultBin VARCHAR(64),
@IsTangible BIT,
@ValuationMethod VARCHAR(16),

@SoldBy VARCHAR(64),
@PurchasedBy VARCHAR(64),
@SoldByToPurchasedByRatio INT,

@JournalID VARCHAR(64),
@RequiresScanning BIT,
@Length FLOAT,
@Width FLOAT,
@Height FLOAT,
@Weight FLOAT,

@DateCreated DATETIME,
@DateModified DATETIME,
@ModifiedBy VARCHAR(64),
@Notes VARCHAR(256),  --Additional8

@IsHidden BIT,
@Discontinued BIT
	
)
AS

BEGIN
/*
DECLARE @StockCode VARCHAR(128) = 'stockcode-1'
DECLARE @StockDescription VARCHAR(256) = 'stockdescription-1'
DECLARE	@StockType VARCHAR(64) = 'Software'
DECLARE	@DefaultContainer VARCHAR(64) = 'Test'
DECLARE	@DefaultBin VARCHAR(64) = 'bintest'
DECLARE @IsTangible BIT = 1
DECLARE	@ValuationMethod VARCHAR(16) = 3

DECLARE	@SoldBy VARCHAR(64) = 'Each'
DECLARE @PurchasedBy VARCHAR(64) = 'm'
DECLARE	@SoldByToPurchasedByRatio INT = 1

DECLARE	@JournalID VARCHAR(64) = -4
DECLARE @RequiresScanning BIT = 0
DECLARE	@Length FLOAT = 0.12
DECLARE	@Width FLOAT = 3.45
DECLARE	@Height FLOAT = 6.78
DECLARE	@Weight FLOAT = 9.01

DECLARE	@DateCreated DATETIME = GETDATE()
DECLARE	@DateModified DATETIME = GETDATE()
DECLARE @ModifiedBy VARCHAR(64) = 1
DECLARE	@Notes VARCHAR(256) = 'Notes Test'  --Additional8
 
DECLARE	@IsHidden BIT = 0
DECLARE	@Discontinued BIT = 0
--*/

-- Data Validation

IF(@IsHidden IS NULL)
BEGIN
SET @IsHidden = 0
END

IF(@Discontinued IS NULL)
BEGIN
SET @Discontinued = 0
END

IF(@IsTangible IS NULL)
BEGIN
SET @IsTangible = 0
END

IF(@RequiresScanning IS NULL)
BEGIN
SET @RequiresScanning = 0
END

IF(@DateCreated IS NULL)
BEGIN
SET @DateCreated = GETDATE()
END

IF(@DateModified IS NULL)
BEGIN
SET @DateModified = GETDATE()
END

-- Lookup inserts

	--StockType
IF(@StockType NOT IN(SELECT [Value] FROM Lookup WHERE Class = 'StockType'))
BEGIN

INSERT INTO Lookup([Value], Class, IsAllDiv, IsOnlineLookup, IsDefault, info)
SELECT
@StockType, 'StockType', 1, 1, 0, 'Resource'

END
	--BuySellUnits

IF(@PurchasedBy NOT IN(SELECT [Value] FROM Lookup WHERE Class = 'BuySellUnits'))
BEGIN
 
INSERT INTO Lookup([Value], Class, IsAllDiv, IsOnlineLookup, IsDefault)
SELECT
@PurchasedBy, 'BuySellUnits', 1, 1, 0

END

IF(@SoldBy NOT IN(SELECT [Value] FROM Lookup WHERE Class = 'BuySellUnits'))
BEGIN
 
INSERT INTO Lookup([Value], Class, IsAllDiv, IsOnlineLookup, IsDefault)
SELECT
@SoldBy, 'BuySellUnits', 1, 1, 0

END


-- Valuation Method

IF(@ValuationMethod = 'FIFO')
BEGIN
SET @ValuationMethod = 1
END

IF(@ValuationMethod = 'LIFO')
BEGIN
SET @ValuationMethod = 2
END

IF(@ValuationMethod = 'Average Cost')
BEGIN
SET @ValuationMethod = 3
END

IF(ISNULL(@ValuationMethod, 0) NOT IN(1,2,3))
BEGIN
SET @ValuationMethod = 3
END


INSERT INTO AccStock(
	StockCode, StockDescription, StockType, DefaultContainerID, DefaultBinName, IsTangible, StockValuationMethod, SoldBy, PurchasedBy, SoldByToPurchasedByRatio, JournalID, RequiresScanning, [Length], [Width], [Height], [Weight], DateCreated, DateModified, ModifiedBy, Additional8, IsHidden, Discontinued)
SELECT TOP 1
	@StockCode, 
	@StockDescription, 
	ST.LookupID, 
	con.LinkLookupID, 
	@DefaultBin, 
	@IsTangible, 
	@ValuationMethod, 
	SB.LookupID, 
	PB.LookupID, 
	@SoldByToPurchasedByRatio, 
	@JournalID, 
	@RequiresScanning, 
	@Length, 
	@Width, 
	@Height, 
	@Weight, 
	@DateCreated, 
	@DateModified, 
	ISNULL((SELECT TOP 1 UserID FROM Users WHERE FirstName = 'Admin'), (SELECT TOP 1 UserID FROM Users)),
	@Notes, 
	@IsHidden, 
	@Discontinued
FROM Lookup ST
LEFT JOIN LinkLookup Con
	ON Con.[Value] = @DefaultContainer
	AND Con.class = 'StockContainer'
LEFT JOIN Lookup SB
	ON SB.[Value] = @SoldBy
	AND SB.class = 'BuySellUnits'
LEFT JOIN Lookup PB
	ON PB.[Value] = @PurchasedBy
	AND PB.class = 'BuySellUnits'
WHERE @StockType = ST.[Value]
AND ST.Class = 'StockType'
AND @StockCode IS NOT NULL
AND @StockDescription IS NOT NULL
AND @StockCode NOT IN(SELECT StockCode FROM AccStock)
AND @StockDescription NOT IN(SELECT StockDescription FROM AccStock)


END;
GO