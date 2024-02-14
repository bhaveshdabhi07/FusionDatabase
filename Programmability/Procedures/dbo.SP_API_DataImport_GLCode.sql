SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_DataImport_GLCode]
(
	@GLType varchar(100),
	@Division varchar(64), 
	@GLGroup varchar(64),
	@ReportHeading varchar(255),
	@GLCode bigint,
	@GLNotes varchar(255),
	@IsTax varchar(8),
	@IsOverhead varchar(8),
	@AlwaysShowOnReports varchar(8)
)
AS

BEGIN

DECLARE @DivisionID bigint = 
(ISNULL(
			(SELECT TOP 1
				LookupID 
			FROM [Lookup] 
			WHERE Class = 'divisions'
			AND [Value] = @Division),
			(SELECT TOP 1
				LookupID 
			FROM [Lookup] 
			WHERE Class = 'divisions')
		)
)

IF (@Division = 'All') 
OR (@Division = '0')
BEGIN
	SET @DivisionID = 0
END;

IF EXISTS 
(
	SELECT 1
	FROM AccGLCode
	WHERE GLCode = @GLCode
	AND	DivisionID = @Division
)
OR @GLCode IS NULL
OR @DivisionID IS NULL
OR @GLGroup IS NULL
OR @GLType IS NULL
BEGIN
	INSERT INTO DataImportErrorLog
	(
		ImportType, ErrorMessage, LogDate
	) 
	SELECT 
		'GLCode', 
		('GL Code "' + ISNULL(TRY_CAST(@GLCode AS varchar), 'NULL') + 
		'" already exists for this division or is invalid. DivisionID: "' + ISNULL(@Division, 'NULL') + '"  GL Group "' + 
		ISNULL(@GLGroup, 'NULL') + '"  GL Type: "' + ISNULL(@GLType, 'NULL') + '"'),
		GETDATE();
	RETURN;
END;

BEGIN TRY
	BEGIN TRANSACTION;

	IF NOT EXISTS 
	(
		SELECT 1
		FROM 
			(
				SELECT 
					LookupID, 
					[Value] 
				FROM [Lookup] WHERE Class = 'JournalType'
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
			)GLG
			WHERE GLG.[Value] = @GLGroup
	)
	BEGIN
	INSERT INTO [Lookup]
	(
		[Value], Class, IsOnlineLookup, IsAllDiv, IsDefault
	)
	SELECT
		@GLGroup,
		'JournalType',
		1,
		1,
		0;
	END;

	DECLARE @GLGroupID bigint =
		(
			SELECT TOP 1 
				LookupID 
			FROM
				(
					SELECT 
						LookupID, 
						[Value] 
					FROM [Lookup] WHERE Class = 'JournalType'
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
				)GLG
			WHERE GLG.[Value] = @GLGroup
		);
	
	SET @IsTax =
		CASE 
			WHEN @IsTax = 'Yes' THEN 1
			WHEN @IsTax = 'No' THEN 0
			WHEN @IsTax = 'Y' THEN 1
			WHEN @IsTax = 'N' THEN 0
			WHEN @IsTax = 1 THEN 1
			ELSE 0
		END;

	SET @IsOverhead =
		CASE 
			WHEN @IsOverhead = 'Yes' THEN 1
			WHEN @IsOverhead = 'No' THEN 0
			WHEN @IsOverhead = 'Y' THEN 1
			WHEN @IsOverhead = 'N' THEN 0
			WHEN @IsOverhead = 1 THEN 1
			ELSE 0
		END;

	SET @AlwaysShowOnReports =
		CASE 
			WHEN @AlwaysShowOnReports = 'Yes' THEN 1
			WHEN @AlwaysShowOnReports = 'No' THEN 0
			WHEN @AlwaysShowOnReports = 'Y' THEN 1
			WHEN @AlwaysShowOnReports = 'N' THEN 0
			WHEN @AlwaysShowOnReports = 1 THEN 1
			ELSE 0
		END;

	INSERT INTO AccGLCode
	(
		GLCategoryID, GLType, DivisionID, GLCode, ReportHeading, IsInActive, GLNotes, IsTax, IsOverhead, AlwaysShowOnReports
	)
	SELECT 
		@GLGroupID,
		@GLType, 
		@DivisionID,
		@GLCode, 
		@ReportHeading, 
		0,
		@GLNotes,
		@IsTax,
		@IsOverhead,
		@AlwaysShowOnReports;
	
	COMMIT TRANSACTION;
END TRY
BEGIN CATCH
	INSERT INTO DataImportErrorLog
	(
		ImportType, ErrorProcedure, ErrorMessage, ErrorLine, ErrorNumber, LogDate
	)
	SELECT
		'GLCode',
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