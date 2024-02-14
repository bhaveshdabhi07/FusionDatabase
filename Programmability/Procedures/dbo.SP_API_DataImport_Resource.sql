SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_DataImport_Resource]
(
	@StockCode VARCHAR(128),
	@StockDescription VARCHAR(256),
	@StockType VARCHAR(64),
	@StockSubType VARCHAR(64),
	@DefaultContainer VARCHAR(64),
	@DefaultBin VARCHAR(64),
	@IsTangible varchar(8),
	@ValuationMethod VARCHAR(16),	
	@SoldBy VARCHAR(64),
	@PurchasedBy VARCHAR(64),
	@SoldByToPurchasedByRatio INT,	
	@GLGroup VARCHAR(64),
	@ReportCategory varchar(255),
	@RequiresScanning varchar(8),
	@Length FLOAT,
	@Width FLOAT,
	@Height FLOAT,
	@Weight FLOAT,	
	@DateCreated DATETIME,
	@DateModified DATETIME,
	@Notes VARCHAR(256),  --Additional8	
	@IsHidden varchar(8),
	@Discontinued varchar(8)
)
AS

BEGIN

	-- Check if StockCode or StockDescription is NULL or if StockCode exists already
IF EXISTS 
	(
		SELECT 1
		FROM AccStock
		WHERE StockCode = @StockCode
	)
OR @StockCode IS NULL
OR @StockDescription IS NULL
BEGIN
	INSERT INTO DataImportErrorLog
	(
		ImportType, ErrorMessage, LogDate
	) 
	SELECT 
		'Resource', 
		('StockCode "' + ISNULL(@StockCode, 'NULL') + '" already exists or is invalid. StockDescription: ' + ISNULL(@StockDescription, 'NULL')),
		GETDATE();
	RETURN;
END;

BEGIN TRY;
	BEGIN TRANSACTION;
	
	--Set GL Group
	DECLARE @JournalID int = 
	(
		SELECT GG.LookupID 
		FROM(
				SELECT LookupID, [Value] 
				FROM Lookup 
				WHERE Class = 'JournalType'
				UNION ALL
				SELECT -1, 'ACCOUNTS RECEIVABLE'
				UNION ALL
				SELECT -2, 'OUTPUT VAT CONTROL'
				UNION ALL
				SELECT -3, 'COST OF SALES'
				UNION ALL
				SELECT -4, 'INVENTORY'
				UNION ALL
				SELECT -5, 'INPUT VAT CONTROL'
				UNION ALL
				SELECT -6, 'BANK'
				UNION ALL
				SELECT -8, 'FOREIGN EXCHANGE'
				UNION ALL
				SELECT -9, 'ACCOUNTS PAYABLE'
				UNION ALL
				SELECT -10, 'UN-RECEIVED INVENTORY'
				UNION ALL
				SELECT -11, 'PREPAID EXPENSE'
				UNION ALL
				SELECT -12, 'CAPITAL'
				UNION ALL
				SELECT -13, 'INVENTORY ADJUSTMENT'
				UNION ALL
				SELECT -14, 'CAPITAL INPUT VAT CONTROL'
				UNION ALL
				SELECT -15, 'CAPITAL OUTPUT VAT CONTROL'
				UNION ALL
				SELECT -16, 'DISCOUNT ALLOWED'
				UNION ALL
				SELECT -17, 'DISCOUNT RECEIVED'
				UNION ALL
				SELECT -18, 'OPENING BALANCE'
			)GG
		WHERE GG.[Value] = @GLGroup
		);

	-- Lookup inserts

	IF NOT EXISTS 
	(
		SELECT TOP 1 LookupID
		FROM Lookup
		WHERE Class = 'GLReportCategory'
		AND [Value] = @ReportCategory
	) 
	AND @ReportCategory IS NOT NULL
	BEGIN
		INSERT INTO Lookup
		(
			[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault
		)
		SELECT
			@ReportCategory, 
			'GLReportCategory', 
			1, 
			1, 
			0;	
	END;


	IF NOT EXISTS 
	(
		SELECT TOP 1 LookupID
		FROM Lookup
		WHERE Class = 'StockType'
		AND [Value] = @StockType
	) 
	AND @StockType IS NOT NULL
	BEGIN
		INSERT INTO Lookup
		(
			[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault, info
		)
		SELECT
			@StockType, 
			'StockType', 
			1, 
			1, 
			0, 
			'Resource';	
	END;
		
	
	IF NOT EXISTS 
	(
		SELECT 1
		FROM Lookup
		WHERE Class = 'BuySellUnits'
		AND [Value] = @PurchasedBy
	) 
	AND @PurchasedBy IS NOT NULL
	BEGIN
		INSERT INTO Lookup
		(
			[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault
		)
		SELECT
			@PurchasedBy, 
			'BuySellUnits', 
			1, 
			1, 
			0;		
	END;
	
	IF NOT EXISTS 
		(
			SELECT 1
			FROM Lookup
			WHERE Class = 'BuySellUnits'
			AND [Value] = @SoldBy
		) 
	AND @SoldBy IS NOT NULL
	BEGIN
		INSERT INTO Lookup
		(
			[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault
		)
		SELECT
			@SoldBy, 
			'BuySellUnits', 
			1, 
			1,
			0;
	END;
	
	
	-- Valuation Method
	
	SET @ValuationMethod = 
	CASE 
		WHEN @ValuationMethod = 'FIFO' THEN 1
		WHEN @ValuationMethod = 'LIFO' THEN 2
		ELSE 3 -- Average Cost
	END;
	

	-- Set Values
	
	DECLARE @ReportCategoryID bigint =
	(
		SELECT 
			LinkLookupID 
		FROM LinkLookup
		WHERE Class = 'GLReportCategory' 
		AND [Value] = @ReportCategory
	)


	DECLARE @DefaultContainerID bigint = 
	(
		SELECT 
			LinkLookupID 
		FROM LinkLookup 
		WHERE Class = 'StockContainer' 
		AND [Value] = @DefaultContainer
	);
	
	DECLARE @DefaultBinID bigint = 
	(
		SELECT 
			LinkLookupID 
		FROM LinkLookup 
		WHERE Class = 'StockBin' 
		AND [Value] = @DefaultBin
	);
	
	DECLARE @SoldByID bigint = 
	(
		SELECT 
			LookupID 
		FROM Lookup 
		WHERE Class = 'BuySellUnits' 
		AND [Value] = @SoldBy
	);
	
	DECLARE @PurchasedByID bigint = 
	(
		SELECT 
			LookupID 
		FROM Lookup 
		WHERE Class = 'BuySellUnits' 
		AND [Value] = @PurchasedBy
	);
	
	DECLARE @StockTypeID bigint = 
	(
		SELECT 
			LookupID 
		FROM Lookup 
		WHERE Class = 'StockType' 
		AND [Value] = @StockType
	);

	IF NOT EXISTS
		(
			SELECT 1
			FROM LinkLookup
			WHERE Class = 'StockSubType'
			AND [Value] = @StockSubType
		) 
		AND @StockType IS NOT NULL
		AND @StockSubType IS NOT NULL
		BEGIN
			INSERT INTO LinkLookup
			(
				[Value], Class, LinkedTo
			)
			SELECT
				@StockSubType, 
				'StockSubType', 
				@StockType;
		END;

	DECLARE @StockSubTypeID int = 
	(
		SELECT 
			LinkLookupID 
		FROM LinkLookup 
		WHERE Class = 'StockSubType' 
		AND [Value] = @StockSubType
	);

	SET @IsTangible =
		CASE 
			WHEN @IsTangible = 'Yes' THEN 1
			WHEN @IsTangible = 'No' THEN 0
			WHEN @IsTangible = 0 THEN 0
			ELSE 1
		END;

	SET @RequiresScanning =
		CASE 
			WHEN @RequiresScanning = 'Yes' THEN 1
			WHEN @RequiresScanning = 'No' THEN 0
			WHEN @RequiresScanning = 1 THEN 1
			ELSE 0
		END;

	SET @IsHidden =
		CASE 
			WHEN @IsHidden = 'Yes' THEN 1
			WHEN @IsHidden = 'No' THEN 0
			WHEN @IsHidden = 1 THEN 1
			ELSE 0
		END;

	SET @Discontinued =
		CASE 
			WHEN @Discontinued = 'Yes' THEN 1
			WHEN @Discontinued = 'No' THEN 0
			WHEN @Discontinued = 1 THEN 1
			ELSE 0
		END;
	
	INSERT INTO AccStock
	(
		StockCode, StockDescription, StockType, SubTypeID, DefaultContainerID, DefaultBinName, IsTangible, StockValuationMethod, SoldBy, PurchasedBy,SoldByToPurchasedByRatio, JournalID, ReportCategoryID, RequiresScanning, [Length], [Width], [Height], [Weight], DateCreated, DateModified, ModifiedBy, Additional8, IsHidden, Discontinued
	)
	SELECT TOP 1
		@StockCode, 
		@StockDescription, 
		@StockTypeID,
		@StockSubTypeID,
		ISNULL(@DefaultContainerID, (SELECT TOP 1 LinkLookupID FROM Linklookup WHERE Class = 'stockcontainer')),
		ISNULL(@DefaultBinID, (SELECT TOP 1 LinkLookupID FROM Linklookup WHERE Class = 'StockBin')),
		@IsTangible, 
		@ValuationMethod, 
		@SoldByID,
		@PurchasedBy, 
		ISNULL(@SoldByToPurchasedByRatio, 1), 
		ISNULL(@JournalID, -4),
		@ReportCategoryID,
		@RequiresScanning,
		@Length, 
		@Width, 
		@Height, 
		@Weight, 
		ISNULL(@DateCreated, GETDATE()), 
		ISNULL(@DateModified, GETDATE()), 
		ISNULL((SELECT TOP 1 UserID FROM Users WHERE UserID = 1), (SELECT TOP 1 UserID FROM Users)),
		@Notes,
		@IsHidden, 
		@Discontinued;
		
		COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		INSERT INTO DataImportErrorLog
		(
			ImportType, ErrorProcedure, ErrorMessage, ErrorLine, ErrorNumber, LogDate
		)
		SELECT
			'Resource',
			ERROR_PROCEDURE() AS ErrorProcedure,
			ERROR_MESSAGE() AS ErrorMessage,
			ERROR_LINE() AS ErrorLine,
			ERROR_NUMBER() AS ErrorNumber,
			GETDATE() AS LogDate

		IF @@TRANCOUNT > 0			
				ROLLBACK TRANSACTION;					
		THROW;
	END CATCH;
END;
GO