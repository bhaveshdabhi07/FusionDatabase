SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_DataImport_Deal]
(
		--Required
	@accountnum nvarchar(50),			--Entity Account Number
	@Contact varchar(64),				--EntityContactID

		--Important
	@Division nvarchar(128),			--Lookup Class 'Divisions'
	@LeadNum varchar(250),
	@LeadName varchar(250),
	@SalesConsultant varchar(64),		--staffid


	@LeadFrom nvarchar(128),			--Lookup Class 'DealFrom'
	@LeadStatus nvarchar(128),			--Lookup Class 'Dealstatus'
	@PipelineProbability nvarchar(32),	--Lookup Class 'pipelineprobability'

	@Description varchar(500),
	@Converted varchar(8),			-- bit
	@CreationDate varchar(32),
	@ExpectedCloseDate varchar(32),

	@PreSalesRep nvarchar(255),			--SalesPresalesID 
	@LeadGenerator nvarchar(255),		--SaleLeadID 
	@TeleSalesRep nvarchar(255),		--SalesTeleID

	--@Products comma separated list of stockids
	@SalesBoard nvarchar(4000),			--SalesBoardID Lookup

	@InitialAmount money,
	@Notes nvarchar(256)
)
AS
BEGIN

DECLARE @EntityID int = 
ISNULL
(
	(SELECT TOP 1 
		EntityID 
	FROM Entity
	WHERE accountnum = @accountnum
	AND IsSupplier = 0),
	(SELECT TOP 1 
		EntityID 
	FROM Entity
	WHERE Company = @accountnum
	AND IsSupplier = 0)
)

SET @Contact = REPLACE(@Contact, ' ', '')

DECLARE @ContactID int =
(
	ISNULL
	(
		(SELECT TOP 1 EntityContactID FROM EntityContact WHERE REPLACE((FirstName + Surname), ' ', '') = @Contact),
		(SELECT TOP 1 EntityContactID FROM EntityContact WHERE EntityID = @EntityID)
	)
)

DECLARE @DivisionID int =
(
	COALESCE
	(
		(SELECT TOP 1 LookupID FROM Lookup WHERE Class = 'divisions' AND [Value] = @Division),
		(SELECT TOP 1 DivisionID FROM EntityDivision WHERE EntityID = @EntityID),
		(SELECT TOP 1 LookupID FROM Lookup WHERE Class = 'divisions')
	)
)

SET @InitialAmount = ISNULL(@InitialAmount, 0.00)

IF @EntityID IS NULL
OR @ContactID IS NULL
OR @DivisionID IS NULL
BEGIN
	INSERT INTO DataImportErrorLog
	(
		ImportType, ErrorMessage, LogDate
	) 
	SELECT 
		'Deal', 
			(
				'EntityID: ' + ISNULL(@EntityID, 'Company account number does not exist. ') +
				'Account number / Company: ' + ISNULL(@accountnum, 'Company account number is required. ') +
				'ContactID: ' + ISNULL(@ContactID, 'No contacts exist for this company. ') +
				'DivisionID: ' + ISNULL(@DivisionID, 'No divisions exist in the system.')
			),
		GETDATE();
	RETURN;
END;

BEGIN TRY;
	BEGIN TRANSACTION;

	DECLARE @EntityTypeID int =
		(
			SELECT TOP 1
				EntityTypeID 
			FROM Entity
			WHERE EntityID = @EntityID
		)

	DECLARE @EntitySubTypeID int =
		(
			SELECT TOP 1
				entitysubtypeid 
			FROM Entity
			WHERE EntityID = @EntityID
		)

	DECLARE @ABCCatID int =
		(
			SELECT TOP 1
				ABCCatID 
			FROM Entity
			WHERE EntityID = @EntityID
		)

	DECLARE @SalesRegionID int =
		(
			SELECT TOP 1
				SalesRegionID 
			FROM Entity
			WHERE EntityID = @EntityID
		)

	IF PATINDEX('%[0-9]%', @PipelineProbability) = 0
		BEGIN
			SET @PipelineProbability = NULL
		END;
	ELSE
		BEGIN
			SET @PipelineProbability = REPLACE(@PipelineProbability, ' ', '')
			SET @PipelineProbability = REPLACE(@PipelineProbability, 'percent', '%')
			SET @PipelineProbability = REPLACE(@PipelineProbability, 'perc', '%')

			IF CHARINDEX('%', @PipelineProbability) = 0
			BEGIN
				SET @PipelineProbability = @PipelineProbability + '%'
			END;
		END


	DECLARE @SalesPresalesID int = 
	(
		SELECT TOP 1
			StaffID
		FROM Staff
		WHERE REPLACE(FullName, ' ', '') = REPLACE(@PreSalesRep, ' ', '')
		OR REPLACE(Firstname + Surname, ' ', '') = REPLACE(@PreSalesRep, ' ', '')
	)


	DECLARE @SaleLeadID int = 
	(
		SELECT TOP 1
			StaffID
		FROM Staff
		WHERE REPLACE(FullName, ' ', '') = REPLACE(@LeadGenerator, ' ', '')
		OR REPLACE(Firstname + Surname, ' ', '') = REPLACE(@LeadGenerator, ' ', '')
	)

	
	DECLARE @SalesTeleID int = 
	(
		SELECT TOP 1
			StaffID
		FROM Staff
		WHERE REPLACE(FullName, ' ', '') = REPLACE(@TeleSalesRep, ' ', '')
		OR REPLACE(Firstname + Surname, ' ', '') = REPLACE(@TeleSalesRep, ' ', '')
	)


	-- Lookup Inserts

	IF NOT EXISTS
	(
		SELECT TOP 1 1
		FROM Lookup
		WHERE Class = 'DealFrom'
		AND [Value] = @LeadFrom
	) 
	AND @LeadFrom IS NOT NULL
	BEGIN
		INSERT INTO Lookup
		(
			[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault
		)
		SELECT
			@LeadFrom, 
			'DealFrom', 
			1, 
			1, 
			0;	
	END;

	IF NOT EXISTS
	(
		SELECT TOP 1 1
		FROM Lookup
		WHERE Class = 'dealstatus'
		AND [Value] = @LeadStatus
	) 
	AND @LeadStatus IS NOT NULL
	BEGIN
		INSERT INTO Lookup
		(
			[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault
		)
		SELECT
			@LeadStatus, 
			'dealstatus', 
			1, 
			1, 
			0;	
	END;

	IF NOT EXISTS
	(
		SELECT TOP 1 1
		FROM Lookup
		WHERE Class = 'pipelineprobability'
		AND [Value] = @PipelineProbability
	) 
	AND @PipelineProbability IS NOT NULL
	BEGIN
		INSERT INTO Lookup
		(
			[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault
		)
		SELECT
			@PipelineProbability, 
			'pipelineprobability', 
			1, 
			1, 
			0;	
	END;

	IF NOT EXISTS
	(
		SELECT TOP 1 1
		FROM Lookup
		WHERE Class = 'SalesBoard'
		AND [Value] = @SalesBoard
	) 
	AND @SalesBoard IS NOT NULL
	BEGIN
		INSERT INTO Lookup
		(
			[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault
		)
		SELECT
			@SalesBoard, 
			'SalesBoard', 
			1, 
			1, 
			0;	
	END;


	SET @SalesConsultant = REPLACE(@SalesConsultant, ' ', '')

	DECLARE @SalesConsID int = 
	(
		SELECT TOP 1 
			StaffID 
		FROM Staff
		WHERE REPLACE((FirstName + Surname), ' ', '') = @SalesConsultant
		OR REPLACE(FullName, ' ', '') = @SalesConsultant
	)


	DECLARE @LeadFromID int = 
	(
		SELECT TOP 1 
			LookupID 
		FROM Lookup 
		WHERE [Value] = @LeadFrom
		AND Class = 'dealFrom'			
	)
	
	DECLARE @LeadStatusID int = 
	(
		SELECT TOP 1 
			LookupID 
		FROM Lookup 
		WHERE [Value] = @LeadStatus
		AND Class = 'dealStatus'
	)

	DECLARE @PipelineProbabilityID int = 
	ISNULL
	(
		(SELECT TOP 1 
			LookupID 
		FROM Lookup 
		WHERE [Value] = @PipelineProbability
		AND Class = 'pipelineprobability'),
		(SELECT TOP 1 
			LookupID 
		FROM Lookup 
		WHERE Class = 'pipelineprobability')
	)

	SET @Converted =
		CASE 
			WHEN @Converted = 'Yes' THEN 1
			WHEN @Converted = 'No' THEN 0
			WHEN @Converted = 'Y' THEN 1
			WHEN @Converted = 'N' THEN 0
			WHEN @Converted = 1 THEN 1
			ELSE 0
		END;

	DECLARE @SalesBoardID int = 
	(
		SELECT TOP 1 
			LookupID 
		FROM Lookup 
		WHERE [Value] = @SalesBoard
		AND Class = 'SalesBoard'
	)

	--Generate LeadNum


	IF @LeadNum IS NULL
	BEGIN
		SET @LeadNum =  
		CONCAT
		(
			(SELECT TOP 1 accountnum FROM Entity WHERE accountnum = @accountnum), '-',
			 FLOOR(RAND() * 100000)
		)
	END;

	IF @LeadName IS NULL
	BEGIN
		SET @LeadName = @LeadNum
	END;

	INSERT INTO LeadDetails
	(
		EntityID, EntityContactID, LeadNum, LeadName, SalesConsID, LeadFromID, StatusID, DivisionID, [Description], Converted, ProbabilityID, 
		DateCreated,ExpectedCloseDate, InitialAmount, Notes, isDeal,
		EntityTypeID, EntitySubTypeID, ABCCatID, Sales_region
	)
	SELECT
		@EntityID,
		@ContactID,
		@LeadNum, 
		@LeadName,
		@SalesConsID,
		@LeadFromID,
		@LeadStatusID,
		@DivisionID,
		@Description,
		@Converted,
		@PipelineProbabilityID,
		ISNULL(TRY_CONVERT(DATETIME, @CreationDate, 101), GETDATE()),
		TRY_CONVERT(DATETIME, @ExpectedCloseDate, 101),
		@InitialAmount,
		@Notes,
		1,
		@EntityTypeID,
		@EntitySubTypeID,
		@ABCCatID,
		@SalesRegionID;


		COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		INSERT INTO DataImportErrorLog
		(
			ImportType, ErrorProcedure, ErrorMessage, ErrorLine, ErrorNumber, LogDate
		)
		SELECT
			'Deal',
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