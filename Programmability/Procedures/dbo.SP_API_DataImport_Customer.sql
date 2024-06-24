SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_DataImport_Customer]
(
	-- Entity
			--Required
	@Company nvarchar(255),		
	@LegalName nvarchar(255),	
	@InActive varchar(8),					--bool. Yes, No, 1, 0, Active, Inactive, Y, N, True, False	
	@accountnum nvarchar(50),

	@EntityType nvarchar(64),				--Lookup Class 'Type'
	@EntityCategory nvarchar(64),			--Lookup Class 'Category'
	@BusCat nvarchar(64),					--Lookup Class 'BusCat'
	@ABCCat nvarchar(64),					--Lookup Class 'abc'
	@EntitySubType varchar(64),				--LinkLookup Class 'SubType'
	@Switchboard nvarchar(255),
	@Fax nvarchar(255),
	@URL nvarchar(255),
	@Email varchar(100),
	@TaxType varchar(32),					--AccTaxType TaxtypeName
	@VATnum nvarchar(50),
	@VATexemptNum nvarchar(50),
	@compregnum nvarchar(50),
	@VendorNumber nvarchar(50),
	@accounttype nvarchar (64),				--Lookup Class 'AccountType'
	@PaymentTerms nvarchar(64),				--Lookup Class 'PaymentTerms'
	@AccountStatus nvarchar(64),			--Lookup Class 'AccStat'
	@Currency nvarchar(64),					--ExchangeRates Table.
	@DefaultPriceCategory varchar(64),		--PriceListID - PriceCategory Lookup
	@CreditLimit money,	
	@SalesConsultant varchar(64),			--Staff FirstName + ' ' + LastName / FullName
	@SalesRegion nvarchar(64),				--Lookup Class 'salesregions'
	@DateAdded varchar(32),
	@Notes nvarchar(256),

	-- Entity Division
	@Division nvarchar(4000),				--Lookup Class 'Divisions'
	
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

	IF @AccountNum IS NULL
	OR @Company IS NULL
	OR @LegalName IS NULL
	BEGIN
		INSERT INTO DataImportErrorLog
		(
			ImportType, ErrorMessage, LogDate
		) 
		SELECT 
			'Customer', 
			(
				'Company: ' + ISNULL(@Company, ' cannot be NULL.') + 
				' LegalName: ' + ISNULL(@LegalName, ' cannot be NULL.') + 
				' Division: ' + ISNULL(@Division, 'Will be set to the default.')
			),
			GETDATE();
		RETURN;
	END;
	

	IF EXISTS
	(
		SELECT 1
		FROM Entity
		WHERE (AccountNum = CONVERT(varchar, @AccountNum) AND ISNULL(IsSupplier, 0) = 0)	
	)
	OR @AccountNum IS NULL
	BEGIN
		INSERT INTO DataImportErrorLog
		(
			ImportType, ErrorMessage, LogDate
		) 
		SELECT 
			'Customer', 
			(
				'Customer account number "' + ISNULL(TRY_CONVERT(varchar, @AccountNum), 'NULL') + '" already exists.' 
			),
			GETDATE();
		RETURN;
	END;

	BEGIN TRY
	
		DECLARE @IsDefaultAddress bit = 1;
		DECLARE @AddressType nvarchar(32) = 'Physical';
		DECLARE @EntityID int;
		
		--Set DivisionID.
		DECLARE @DivisionID int = 
		COALESCE
		(		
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
				AND IsDefault = 1),
			(
				SELECT TOP 1 
					LookupID
				FROM Lookup
				WHERE Class = 'Divisions'
			)
		);

		-- Email validation.
		IF
		(
				@Email NOT LIKE '%_@_%._%' 
			OR	@Email LIKE '%[^a-zA-Z0-9@._]%'
		)
		BEGIN
			SET @Email = NULL;
		END;

	
		-- Insert lookups that don't exist.
		
		IF NOT EXISTS
		(
			SELECT 
				1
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


		IF NOT EXISTS
		(
			SELECT 1
			FROM Lookup
			WHERE Class = 'PriceCategory'
			AND [Value] = @DefaultPriceCategory
		) 
		AND @DefaultPriceCategory IS NOT NULL
		BEGIN
			INSERT INTO Lookup
			(
				[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault
			)
			SELECT
				@DefaultPriceCategory, 
				'PriceCategory', 
				1, 
				1, 
				0;	
		END;

		
		-- Set LookupIDs
		DECLARE @EntityTypeID int = 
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
		AND @EntityTypeID IS NOT NULL
		AND @EntitySubType IS NOT NULL
		BEGIN
			INSERT INTO LinkLookup
			(
				[Value], Class, LinkedTo
			)
			SELECT
				@EntitySubType, 
				'SubType', 
				@EntityTypeID;
		END;

		DECLARE @EntitySubTypeID int = 
		(	
			SELECT TOP 1
				LinkLookupID 
			FROM LinkLookup 
			WHERE Class = 'SubType' 
			AND [Value] = @EntitySubType
		);

		DECLARE @EntityCategoryID int = 
		(	
			SELECT TOP 1
				LookupID 
			FROM Lookup 
			WHERE Class = 'Category' 
			AND [Value] = @EntityCategory
		);
		
		DECLARE @ABCCatID int =
		(		
			SELECT TOP 1
				LookupID 
			FROM Lookup 
			WHERE Class = 'abc' 
			AND [Value] = @ABCCat
		);
		
		DECLARE @BusCatID int =
		(	
			SELECT TOP 1
				LookupID 
			FROM Lookup 
			WHERE Class = 'BusCat' 
			AND [Value] = @BusCat
		);
		
		DECLARE @accounttypeID int =
		(
			SELECT TOP 1
				LookupID 
			FROM Lookup 
			WHERE Class = 'AccountType' 
			AND [Value] = @accounttype
		);

		DECLARE @DefaultPriceCategoryID int = 
		(	
			SELECT TOP 1
				LookupID 
			FROM Lookup 
			WHERE Class = 'PriceCategory' 
			AND [Value] = @DefaultPriceCategory
		);
		
		DECLARE @CurrencyID int = 
			COALESCE(
						(SELECT TOP 1 ExchangeRateID FROM ExchangeRates WHERE CurrencyCode = @Currency),
						(SELECT TOP 1 ExchangeRateID FROM ExchangeRates WHERE Currency = @Currency),
						(SELECT TOP 1 ExchangeRateID FROM ExchangeRates WHERE IsDefault = 1),
						(SELECT TOP 1 ExchangeRateID FROM ExchangeRates WHERE CurrencyCode = 'ZAR' OR Currency = 'R'),
						(SELECT TOP 1 ExchangeRateID FROM ExchangeRates)
					)
		
		DECLARE @PaymentTermsID int = 
		(	
			SELECT TOP 1
				LookupID 
			FROM Lookup 
			WHERE Class = 'PaymentTerms' 
			AND [Value] = @PaymentTerms
		);
		
		DECLARE @accountstatusID int = 
		(	
			SELECT TOP 1
				LookupID 
			FROM Lookup 
			WHERE Class = 'AccStat' 
			AND [Value] = @accountstatus
		);
		
		DECLARE @SalesRegionID int = 
		(
			SELECT TOP 1
				LookupID 
			FROM Lookup 
			WHERE Class = 'SalesRegions' 
			AND [Value] = @SalesRegion
		);
				

		SET @TaxType =
		CASE 
			WHEN
				@TaxType LIKE '%Exempt%'
			THEN 
				(SELECT TOP 1 TaxtypeID FROM AccTaxType WHERE TaxTypeName LIKE '%Exempt%')	
			WHEN 
				@TaxType LIKE '%Zero%'
			THEN 
				(SELECT TOP 1 TaxtypeID FROM AccTaxType WHERE TaxTypeName LIKE '%Zero%')
		END

		IF @TaxType LIKE '%Exempt%'
		BEGIN
			SET @VATexemptNum = @VATnum
		END

		DECLARE @DecimalTaxType decimal(18, 4) = TRY_CAST(REPLACE(@TaxType, '.', '') AS decimal(18,4))

		DECLARE @TaxTypeID int = 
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
			WHEN @InActive = 'True' THEN 1
			WHEN @InActive = 'False' THEN 0
			WHEN @Inactive = 'Y' THEN 1
			WHEN @Inactive = 'N' THEN 0
			WHEN @Inactive = 1 THEN 1
			ELSE 0
		END;

		SET @SalesConsultant = REPLACE((TRY_CONVERT(varchar, @SalesConsultant)), ' ', '')

		DECLARE @SalesConsultantID int =
		(
			SELECT TOP 1 
				StaffID 
			FROM Staff 
			WHERE REPLACE(FullName, ' ', '') = @SalesConsultant 
			OR REPLACE(CONCAT(Firstname, Surname), ' ', '') = @SalesConsultant
			OR REPLACE(Firstname, ' ', '') = @SalesConsultant
		)

		-- Entity
			
		INSERT INTO Entity
		(
			InActive, IsSupplier, Company, LegalName, EntityTypeID, entitysubtypeid, EntityCategoryID, EntityCreatorID, EntityUpdaterID, ABCCatID, BusCatID, Notes, 
			DateAdded, DateModified, Switchboard, Fax, [URL], Email, VATnum, VATexemptNum, TaxTypeID, accounttypeid, compregnum, accountnum, Currency, CreditLimit, 
			PriceListID, PaymentTerms, AccStatID, VendorNumber, SalesConsID, SalesRegionID
		)
		SELECT TOP 1
			@InActive,
			0,
			@Company,
			@LegalName,
			@EntityTypeID,
			@EntitySubTypeID,
			@EntityCategoryID, 
			ISNULL((SELECT TOP 1 StaffID FROM Staff WHERE Firstname = 'Admin'), (SELECT TOP 1 StaffID FROM Staff)) AS EntityCreatorID,
			ISNULL((SELECT TOP 1 StaffID FROM Staff WHERE Firstname = 'Admin'), (SELECT TOP 1 StaffID FROM Staff)) AS EntityUpdaterID,
			@ABCCatID,
			@BusCatID, 
			@Notes,
			ISNULL(TRY_CONVERT(DATETIME, @DateAdded, 101), GETDATE()),
			GETDATE(),
			@Switchboard,
			@Fax,
			@URL,
			@Email,
			@VATnum,
			@VATexemptNum,
			@TaxTypeID,
			@accounttypeID,
			@compregnum, 
			@accountnum,
			@CurrencyID,
			@CreditLimit,
			@DefaultPriceCategoryID,
			@PaymentTermsID,
			@accountstatusID, 
			@VendorNumber,
			@SalesConsultantID,
			@SalesRegion;
		
		
		--EntityDivision
		
		SET @EntityID = 
		(
			SELECT 
				MAX(EntityID) 
			FROM Entity 
			WHERE accountnum = @accountnum 
			AND ISNULL(IsSupplier, 0) = 0
		);


		IF @Division LIKE '%,%' AND @EntityID IS NOT NULL
		BEGIN
			INSERT INTO EntityDivision
			(
				EntityID, DivisionID
			)
			SELECT
				@EntityID, 
				Div.LookupID
			FROM STRING_SPLIT(@Division, ',')DivList
			LEFT JOIN Lookup Div
				ON Div.[Value] = RTRIM(LTRIM([DivList].[value]))
				AND Div.Class = 'Divisions' 
			LEFT JOIN EntityDivision ED
				ON ED.EntityID = @EntityID
				AND ED.DivisionID = Div.LookupID
			WHERE ED.EntityDivisionID IS NULL
			AND Div.LookupID IS NOT NULL
			--WHERE CONCAT(@EntityID, Div.LookupID) NOT IN(SELECT CONCAT(EntityID, DivisionID) FROM EntityDivision)
			
		END;

		IF RTRIM(LTRIM(@Division)) = 'All'
		BEGIN
			INSERT INTO EntityDivision
			(
				EntityID,
				DivisionID
			)
			SELECT 
				@EntityID,
				Div.LookupID
			FROM (SELECT Class, [Value], LookupID FROM Lookup) Div
			LEFT JOIN EntityDivision ED
				ON ED.EntityID = @EntityID
				AND ED.DivisionID = Div.LookupID
			WHERE Div.Class = 'divisions'
			AND ED.EntityDivisionID IS NULL
			AND Div.LookupID IS NOT NULL
			--AND CONCAT(@EntityID, L.LookupID) NOT IN(SELECT CONCAT(EntityID, DivisionID) FROM EntityDivision)
		END;

			/*SELECT 
				LookupID
			INTO #AllDivIDs
			FROM Lookup
			WHERE Class = 'divisions';
			
			DECLARE @CurrentLookupID int;
			
			WHILE (SELECT COUNT(*) FROM #AllDivIDs) > 0
			BEGIN
			    SET @CurrentLookupID = (SELECT TOP 1 LookupID FROM #AllDivIDs);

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

			    DELETE TOP(1) FROM #AllDivIDs
			END;

			DROP TABLE #AllDivIDs;*/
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
		SET @IsDefaultAddress = 
		CASE 
			WHEN @PhysicalAddress1 IS NULL 
			THEN 1 
			ELSE 0 
		END;
		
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