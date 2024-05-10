SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_DataImport_Debtor_Opening_Balance]
(	
	@AccountNum nvarchar(50),
	@DateCreated datetime,
	@AmtCurrent money,
	@Amt30 money,
	@Amt60 money,
	@Amt90 money,
	@Amt120 money,
	@Currency nvarchar(8),
	@Division nvarchar(128),
	@ROE int
)
AS
BEGIN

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
	
	--Set EntityID.
	DECLARE @EntityID int = 
	(
		SELECT 
			MAX(EntityID) 
		FROM Entity 
		WHERE accountnum = @accountnum 
		AND ISNULL(IsSupplier, 0) = 0
		AND ISNULL(InActive, 0) = 0
	);

	--Check required fields
	IF @EntityID IS NULL
	OR @DateCreated IS NULL
	OR @DivisionID IS NULL
	BEGIN
		INSERT INTO DataImportErrorLog
		(
			ImportType, ErrorMessage, LogDate
		) 
		SELECT 
			'Debtor Opening Balance', 
			(
				'Company account number ' + ISNULL(@accountnum, 'cannot be found for an active company. ') + 
				'Date Created ' + CONVERT(varchar, ISNULL(@DateCreated, ' is mandatory.')) +
				' Division: ' + ISNULL(@Division, ' No division configured.')
			),
			GETDATE();
		RETURN;
	END;
	
	--Check if there are any amounts to be captured in this record.
	IF 
	(
			@AmtCurrent IS NULL 
		AND @Amt30 IS NULL 
		AND @Amt60 IS NULL 
		AND @Amt90 IS NULL 
		AND @Amt120 IS NULL
	)
	BEGIN
		INSERT INTO DataImportErrorLog
		(
			ImportType, ErrorMessage, LogDate
		) 
		SELECT 
			'Debtor Opening Balance', 
			'No amounts to capture.',
			GETDATE();
		RETURN;
	END;

	BEGIN TRY
		
		INSERT INTO AccOPENINGBALANCE
		(
			EntityID, DateCreated, AmtCurrent, Amt30, Amt60, Amt90, Amt120, UseEC, Currency, DivisionID, ROE
		)
		SELECT
			@EntityID,
			@DateCreated,
			ISNULL(@AmtCurrent * -1, 0),
			ISNULL(@Amt30 * -1, 0),
			ISNULL(@Amt60 * -1, 0),
			ISNULL(@Amt90 * -1, 0),
			ISNULL(@Amt120 * -1, 0),
			0,
			ISNULL(@Currency, 'R'),
			@DivisionID,
			ISNULL(@ROE, 1)


	END TRY
	BEGIN CATCH

		INSERT INTO DataImportErrorLog
		(
			ImportType, ErrorProcedure, ErrorMessage, ErrorLine, ErrorNumber, LogDate
		)
		SELECT
			'Debtor Opening Balance',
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