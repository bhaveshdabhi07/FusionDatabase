SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_DataImport_Customer]
(
	-- Entity
			--Required
	@Company nvarchar(255),		
	@LegalName nvarchar(255),	
	@InActive varchar(8),				
	@accountnum nvarchar(50),

	@EntityType nvarchar(64),		--Lookup Class 'Type'
	@EntityCategory nvarchar(64),	--Lookup Class 'Category'
	@BusCat nvarchar(64),			--Lookup Class 'BusCat'
	@ABCCat nvarchar(64),			--Lookup Class 'abc'
	@EntitySubType varchar(64),		--LinkLookup Class 'SubType'
	@Switchboard nvarchar(255),
	@Fax nvarchar(255),
	@URL nvarchar(255),
	@Email varchar(100),
	@TaxType varchar(32),			--AccTaxType TaxtypeName
	@VATnum nvarchar(50),
	@VATexemptNum nvarchar(50),
	@compregnum nvarchar(50),
	@VendorNumber nvarchar(50),
	@accounttype nvarchar (64),		--Lookup Class 'AccountType'
	@PaymentTerms nvarchar(64),		--Lookup Class 'PaymentTerms'
	@AccountStatus nvarchar(64),	--Lookup Class 'AccStat'
	@Currency nvarchar(64),			--ExchangeRates Table
	@CreditLimit money,	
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

IF EXISTS
(
	SELECT 1
	FROM Entity
	WHERE (AccountNum = TRY_CONVERT(varchar, @AccountNum) AND IsSupplier = 0)	
)
OR @Company IS NULL
OR @AccountNum IS NULL
OR @LegalName IS NULL
BEGIN
	INSERT INTO DataImportErrorLog
	(
		ImportType, ErrorMessage, LogDate
	) 
	SELECT 
		'Customer', 
		('AccountNumber "' + ISNULL(TRY_CONVERT(varchar, @AccountNum), 'NULL') + '" already exists or is invalid. Company: ' + ISNULL(@Company, 'NULL') + ' LegalName: ' + ISNULL(@LegalName, 'NULL') ),
		GETDATE();
	RETURN;
END;	

	BEGIN TRY
		BEGIN TRANSACTION;

		

		DECLARE @IsDefaultAddress bit = 1;
		DECLARE @AddressType nvarchar(32) = 'Physical';
		DECLARE @EntityID int;

		DECLARE @DivisionID INT = 
		ISNULL(
				(
					SELECT TOP 1 
						LookupID
					FROM Lookup
					WHERE [Value] = @Division
					AND Class = 'Divisions'
				), 
				(
					SELECT TOP 1 
						LookupID
					FROM Lookup
					WHERE Class = 'Divisions'
				));

		IF
		(
			@Email NOT LIKE '%_@_%._%' 
			OR @Email LIKE '%[^a-zA-Z0-9@._]%'
		)
		BEGIN
			SET @Email = NULL;
		END;
	
		-- Lookup Inserts
		
		IF NOT EXISTS
		(
			SELECT 1
			FROM Lookup
			WHERE Class = 'Type'
			AND [Value] = @EntityType
		) 
		AND @EntityType IS NOT NULL
		BEGIN
			INSERT INTO Lookup
			(
				[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault
			)
			SELECT
				@EntityType, 
				'Type', 
				1, 
				1, 
				0;
		END;
				
			
		IF NOT EXISTS
		(
			SELECT 1
			FROM Lookup
			WHERE Class = 'Category'
			AND [Value] = @EntityCategory
		) 
		AND @EntityCategory IS NOT NULL
		BEGIN
			INSERT INTO Lookup
			(
				[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault
			)
			SELECT
				@EntityCategory, 
				'Category', 
				1, 
				1, 
				0;	
		END;
			
		IF NOT EXISTS
		(
			SELECT 1
			FROM Lookup
			WHERE Class = 'ABC'
			AND [Value] = @ABCCat
		) 
		AND @ABCCat IS NOT NULL
		BEGIN	
			INSERT INTO Lookup([Value], Class, IsAllDiv, IsOnlineLookup, IsDefault)
			SELECT
				@ABCCat, 
				'ABC', 
				1, 
				1, 
				0;	
		END;
				
		IF NOT EXISTS
		(
			SELECT 1
			FROM Lookup
			WHERE Class = 'BusCat'
			AND [Value] = @BusCat
		) 
		AND @BusCat IS NOT NULL
		BEGIN
			INSERT INTO Lookup([Value], Class, IsAllDiv, IsOnlineLookup, IsDefault)
			SELECT
				@BusCat, 
				'BusCat', 
				1, 
				1, 
				0;		
		END;
			
		IF NOT EXISTS
		(
			SELECT 1
			FROM Lookup
			WHERE Class = 'AccountType'
			AND [Value] = @accounttype
		) 
		AND @accounttype IS NOT NULL
		BEGIN
			INSERT INTO Lookup
			(
				[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault
			)
			SELECT
				@accounttype, 
				'AccountType', 
				1, 
				1, 
				0;		
		END;		
		
		IF NOT EXISTS
			(
				SELECT 1
				FROM Lookup
				WHERE Class = 'PaymentTerms'
				AND [Value] = @PaymentTerms
			) 
		AND @PaymentTerms IS NOT NULL
		BEGIN
			INSERT INTO Lookup
			(
				[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault
			)
			SELECT
				@PaymentTerms, 
				'PaymentTerms', 
				1, 
				1, 
				0;		
		END;
			
		IF NOT EXISTS
		(
			SELECT 1
			FROM Lookup
			WHERE Class = 'AccStat'
			AND [Value] = @AccountStatus
		) 
		AND @AccountStatus IS NOT NULL
		BEGIN
			INSERT INTO Lookup
			(
				[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault
			)
			SELECT
				@AccountStatus, 
				'AccStat', 
				1, 
				1, 
				0;		
		END;
				
		IF NOT EXISTS
		(
			SELECT 1
			FROM Lookup
			WHERE Class = 'SalesRegions'
			AND [Value] = @SalesRegion
		) 
		AND @SalesRegion IS NOT NULL
		BEGIN
			INSERT INTO Lookup
			(
				[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault
			)
			SELECT
				@SalesRegion, 
				'SalesRegions', 
				1, 
				1, 
				0;	
		END;
		
		-- Set LookupIDs
		SET @EntityType = 
		(	
			SELECT TOP 1
				LookupID 
			FROM Lookup 
			WHERE Class = 'Type' 
			AND [Value] = @EntityType
		);

		IF NOT EXISTS
		(
			SELECT 1
			FROM LinkLookup
			WHERE Class = 'SubType'
			AND [Value] = @EntitySubType
		) 
		AND @EntityType IS NOT NULL
		AND @EntitySubType IS NOT NULL
		BEGIN
			INSERT INTO LinkLookup
			(
				[Value], Class, LinkedTo
			)
			SELECT
				@EntitySubType, 
				'SubType', 
				@EntityType;
		END;

		SET @EntitySubType = 
		(	
			SELECT TOP 1
				LinkLookupID 
			FROM LinkLookup 
			WHERE Class = 'SubType' 
			AND [Value] = @EntitySubType
		);

		SET @EntityCategory = 
		(	
			SELECT TOP 1
				LookupID 
			FROM Lookup 
			WHERE Class = 'Category' 
			AND [Value] = @EntityCategory
		);
		
		SET @ABCCat =
		(		
			SELECT TOP 1
				LookupID 
			FROM Lookup 
			WHERE Class = 'abc' 
			AND [Value] = @ABCCat
		);
		
		SET @BusCat =
		(	
			SELECT TOP 1
				LookupID 
			FROM Lookup 
			WHERE Class = 'BusCat' 
			AND [Value] = @BusCat
		);
		
		SET @accounttype =
		(
			SELECT TOP 1
				LookupID 
			FROM Lookup 
			WHERE Class = 'AccountType' 
			AND [Value] = @accounttype
		);
		
		SET @Currency = 
			COALESCE(
						(SELECT TOP 1 ExchangeRateID FROM ExchangeRates WHERE CurrencyCode = @Currency),
						(SELECT TOP 1 ExchangeRateID FROM ExchangeRates WHERE Currency = @Currency),
						(SELECT TOP 1 ExchangeRateID FROM ExchangeRates WHERE IsDefault = 1),
						(SELECT TOP 1 ExchangeRateID FROM ExchangeRates WHERE CurrencyCode = 'ZAR' OR Currency = 'R'),
						(SELECT TOP 1 ExchangeRateID FROM ExchangeRates)
					)
		
		SET @PaymentTerms = 
		(	
			SELECT TOP 1
				LookupID 
			FROM Lookup 
			WHERE Class = 'PaymentTerms' 
			AND [Value] = @PaymentTerms
		);
		
		SET @accountstatus = 
		(	
			SELECT TOP 1
				LookupID 
			FROM Lookup 
			WHERE Class = 'AccStat' 
			AND [Value] = @accountstatus
		);
		
		SET @SalesRegion = 
		(
			SELECT TOP 1
				LookupID 
			FROM Lookup 
			WHERE Class = 'SalesRegions' 
			AND [Value] = @SalesRegion
		);
		
		DECLARE @DecimalTaxType decimal(18, 4) = TRY_CAST(REPLACE(@TaxType, '.', '') AS decimal(18,4))
		SET @TaxType = 
		COALESCE
		(
			(SELECT TOP 1 TaxTypeID FROM AccTaxType WHERE TaxTypeName = @TaxType), --15% / VAT 15%
			(SELECT TOP 1 TaxTypeID FROM AccTaxType WHERE Taxpercentage = (@DecimalTaxType)), --0.15
			(SELECT TOP 1 TaxTypeID FROM AccTaxType WHERE Taxpercentage = @Taxtype) --15
		); 

		SET @Inactive =
		CASE 
			WHEN @Inactive = 'Yes' THEN 1
			WHEN @Inactive = 'No' THEN 0
			WHEN @Inactive = 'Y' THEN 1
			WHEN @Inactive = 'N' THEN 0
			WHEN @Inactive = 1 THEN 1
			ELSE 0
		END;
		
		-- Entity
			
		INSERT INTO Entity
		(InActive, IsSupplier, Company, LegalName, EntityTypeID, entitysubtypeid, EntityCategoryID, EntityCreatorID, EntityUpdaterID, ABCCatID, BusCatID, Notes, DateAdded, DateModified, Switchboard, Fax, [URL], Email, VATnum, VATexemptNum, TaxTypeID, accounttypeid, compregnum, accountnum, Currency, CreditLimit, PaymentTerms, AccStatID,	VendorNumber, SalesConsID, SalesRegionID)
		SELECT TOP 1
			@InActive,
			0,
			@Company,
			@LegalName,
			@EntityType,
			@EntitySubType,
			@EntityCategory, 
			ISNULL((SELECT TOP 1 StaffID FROM Staff WHERE Firstname = 'Admin'), (SELECT TOP 1 StaffID FROM Staff)) AS EntityCreatorID,
			ISNULL((SELECT TOP 1 StaffID FROM Staff WHERE Firstname = 'Admin'), (SELECT TOP 1 StaffID FROM Staff)) AS EntityUpdaterID,
			@ABCCat,
			@BusCat, 
			@Notes,
			ISNULL(TRY_CONVERT(DATETIME, @DateAdded, 101), GETDATE()),
			GETDATE(),
			@Switchboard,
			@Fax,
			@URL,
			@Email,
			@VATnum,
			@VATexemptNum,
			@TaxType,
			@accounttype,
			@compregnum, 
			@accountnum,
			@Currency,
			@CreditLimit,
			@PaymentTerms,
			@AccountStatus, 
			@VendorNumber,
			(SELECT TOP 1 StaffID FROM Staff WHERE FullName = @SalesConsultant OR CONCAT(Firstname, ' ', Surname) = @SalesConsultant),
			@SalesRegion;
		
		
		--EntityDivision
		
		SET @EntityID = 
		(
			SELECT 
				MAX(EntityID) 
			FROM Entity 
			WHERE accountnum = @accountnum 
			AND IsSupplier = 0
		);
		
		IF @Division = 'All'
		BEGIN
			SELECT 
				LookupID
			INTO #Temp
			FROM Lookup
			WHERE Class = 'divisions';
			
			DECLARE @CurrentLookupID INT;
			
			WHILE (SELECT COUNT(*) FROM #Temp) > 0
			BEGIN
			    SET @CurrentLookupID = (SELECT TOP 1 LookupID FROM #Temp);

				IF NOT EXISTS
					(
						SELECT 1
						FROM EntityDivision 
						WHERE EntityID = @EntityID 
						AND DivisionID = @CurrentLookupID
					)
				AND @EntityID IS NOT NULL
				AND @CurrentLookupID IS NOT NULL
				BEGIN
					INSERT INTO EntityDivision
					(
						EntityID, DivisionID
					)
					SELECT
						@EntityID, 
						@CurrentLookupID;
				END;

			    DELETE TOP(1) FROM #Temp
			END;

			DROP TABLE #Temp;
		END
		ELSE
		IF NOT EXISTS
			(
				SELECT 1
				FROM EntityDivision 
				WHERE EntityID = @EntityID 
				AND DivisionID = @DivisionID
			)
		AND @EntityID IS NOT NULL
		AND @DivisionID IS NOT NULL
	
		BEGIN
			INSERT INTO EntityDivision
			(
				EntityID, DivisionID
			)
			SELECT TOP 1
				@EntityID,
				@DivisionID;		
		END;
		
		
		-- EntityAddress
				
		INSERT INTO EntityAddress(EntityID, AddressType, Address1, Address2, Address3, City, Region, Code, Country, IsDefault)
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
		AND NOT EXISTS
			(
				SELECT TOP 1 
					EntityID 
				FROM EntityAddress EA
				WHERE EA.AddressType = 'Physical' 
				AND	EA.EntityID = @EntityID
			);
		
		
		SET @AddressType = 'Postal';		
		SET @IsDefaultAddress = CASE WHEN @PhysicalAddress1 IS NULL THEN 1 ELSE 0 END;
		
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
		AND NOT EXISTS
			(
				SELECT TOP 1 
					EntityID 
				FROM EntityAddress EA 
				WHERE EA.AddressType = 'Postal' 
				AND EA.EntityID = @EntityID
			);


		COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		INSERT INTO DataImportErrorLog
		(
			ImportType, ErrorProcedure, ErrorMessage, ErrorLine, ErrorNumber, LogDate
		)
		SELECT
			'Customer',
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