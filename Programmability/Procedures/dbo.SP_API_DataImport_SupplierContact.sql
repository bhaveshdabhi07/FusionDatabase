SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_DataImport_SupplierContact]
(
	@AccountNum varchar(100),
	@FirstName varchar(100), 
	@Surname varchar(100),
	@Initials varchar(16),
	@Title nvarchar(16),
	@Gender nvarchar(64),
	@Phone1 nvarchar(50),
	@Cell nvarchar(50),
	@Fax nvarchar(50),
	@Email nvarchar(500),
	@Inactive varchar(8),
	@IsDefault varchar(8),
	@Division nvarchar(128),
	@Notes nvarchar(255)
)
AS

/*
DECLARE	@AccountNum varchar(100) = 'ml'
DECLARE	@FirstName varchar(100) = 'Mi'
DECLARE	@Surname varchar(100) = 'Leada'
DECLARE	@Initials varchar(16) = 'ML'
DECLARE	@Title nvarchar(16) = 'Mr.'
DECLARE	@Gender nvarchar(64) = 'M'
DECLARE	@Phone1 nvarchar(50) = '0902391213'
DECLARE	@Cell nvarchar(50) = '4545101'
DECLARE	@Fax nvarchar(50) = '545640224'
DECLARE	@Email nvarchar(500) = '1@1.com'
DECLARE	@Inactive varchar(8) = 'N'
DECLARE	@IsDefault varchar(8) = 1
DECLARE	@Division nvarchar(128) = 'FUS002'
DECLARE	@Notes nvarchar(255) = 'notees'
*/

BEGIN
	BEGIN TRY

	-- Set EntityID from AccountNumber.
	DECLARE @EntityID int = 
	(	
		SELECT TOP 1
			EntityID 
		FROM Entity 
		WHERE ISNULL(IsSupplier, 0) = 1 
		AND accountnum = @AccountNum
	);
	
	IF
	(
		   @AccountNum IS NULL
		OR @EntityID IS NULL
		OR @FirstName IS NULL
	)
	BEGIN
		INSERT INTO DataImportErrorLog
		(
			ImportType, ErrorMessage, LogDate
		) 
		SELECT 
			'SupplierContact', 
			'AccountNumber ' + ISNULL(@accountnum, 'is NULL. ') +
			'FirstName ' + ISNULL(@FirstName, 'is NULL. ') +
			'EntityID ' + ISNULL(@EntityID, 'is NULL.'),
			GETDATE();
		RETURN;
	END;
	
	
	IF EXISTS
	(
		SELECT 1
		FROM EntityContact EC
		LEFT JOIN (SELECT EntityID, accountnum, IsSupplier FROM Entity) E
			ON E.EntityID = EC.EntityID
		WHERE (E.AccountNum = CONVERT(varchar, @AccountNum) AND ISNULL(E.IsSupplier, 0) = 1)
		AND REPLACE((FirstName + Surname), ' ', '') = REPLACE((@FirstName + @Surname), ' ', '') 
	)
	BEGIN
	INSERT INTO DataImportErrorLog
	(
		ImportType, ErrorMessage, LogDate
	)
	SELECT 
		'SupplierContact' AS ImportType, 
		CONCAT('Contact ', ISNULL(@FirstName, 'NULL'), ' ', ISNULL(@Surname, ''), ' already exists for ', 
		(SELECT TOP 1 ISNULL(Company, '') FROM Entity WHERE EntityID = @EntityID AND ISNULL(IsSupplier, 0) = 1)) AS ErrorMessage,
		GETDATE() AS LogDate;
	RETURN;
	END;
	

	--Set Division.
	DECLARE @DivisionID int = 
	COALESCE
	(
		(SELECT TOP 1 LookupID FROM Lookup WHERE Class = 'Divisions' AND [Value] = @Division),
		(SELECT TOP 1 DivisionID FROM EntityDivision WHERE EntityID = (SELECT TOP 1 EntityID FROM Entity WHERE @AccountNum = accountnum)),
		(SELECT TOP 1 LookupID FROM Lookup WHERE Class = 'Divisions' AND IsDefault = 1),
		(SELECT TOP 1 LookupID FROM Lookup WHERE Class = 'Divisions')
	)
	
	--Lookup Inserts
	IF NOT EXISTS
	(
		SELECT 1
		FROM Lookup
		WHERE Class = 'Title'
		AND [Value] = @Title
	) 
	AND @Title IS NOT NULL
	BEGIN
		INSERT INTO Lookup
		(
			[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault
		)
		SELECT
			@Title, 
			'Title', 
			1, 
			1, 
			0;
	END;
	

	--Set LookupIDs from Values.
	DECLARE @TitleID int =	
	(	
		SELECT TOP 1
			LookupID 
		FROM Lookup 
		WHERE Class = 'Title'
		AND [Value] = @Title
	);
	
	DECLARE @GenderID int =
	CASE 
		WHEN @Gender LIKE 'M%' THEN (SELECT TOP 1 LookupID FROM Lookup WHERE Class = 'Gender' AND [Value] LIKE 'M%')
		WHEN @Gender LIKE 'F%' THEN (SELECT TOP 1 LookupID FROM Lookup WHERE Class = 'Gender' AND [Value] LIKE 'F%')
		ELSE (SELECT TOP 1 LookupID FROM Lookup WHERE Class = 'Gender' AND [Value] NOT LIKE 'M%' AND [Value] NOT LIKE 'F%')
	END;

	SET @Inactive =
	CASE 
		WHEN @Inactive = 'Yes' THEN 1
		WHEN @Inactive = 'No' THEN 0
		WHEN @Inactive = 'Y' THEN 1
		WHEN @Inactive = 'N' THEN 0
		WHEN @Inactive = 1 THEN 1
		ELSE 0
	END;

	SET @IsDefault =
	CASE 
		WHEN @IsDefault = 'Yes' THEN 1
		WHEN @IsDefault = 'No' THEN 0
		WHEN @IsDefault = 'Y' THEN 1
		WHEN @IsDefault = 'N' THEN 0
		WHEN @IsDefault = 1 THEN 1
		ELSE 0
	END;
		

	-- Valid Email Check
	IF (@Email NOT LIKE '%_@_%._%' OR
		@Email LIKE '%[^a-zA-Z0-9@._]%')
	BEGIN
		SET @Email = NULL;
	END;

	--EntityContact insert.
	
	INSERT INTO EntityContact
	(
		EntityID, FirstName, Surname, Title, Initials, Phone1, Cell, Email, Fax, Notes, DateAdded, DateModified, Gender, InActive, IsDefault
	)
	SELECT TOP 1 
		@EntityID,
		@FirstName,
		@Surname,
		@TitleID,
		@Initials,
		@Phone1,
		@Cell,
		@Email,
		@Fax,
		@Notes,
		GETDATE(),
		GETDATE(),
		@GenderID,
		@Inactive,
		ISNULL(@IsDefault, 0)
	SELECT * FROM EntityContactDivision
	
	--EntityContactDivision insert.
	INSERT INTO EntityContactDivision
	(
		EntitycontactID, DivisionID
	)
	SELECT TOP 1
		EC.EntityContactID, 
		@DivisionID
	FROM EntityContact EC
	LEFT JOIN Entity E
		ON E.EntityID = EC.EntityID
		AND ISNULL(E.IsSupplier, 0) = 1
	WHERE 
		EC.FirstName = @FirstName
	AND EC.Surname = @Surname
	AND EC.InActive = @Inactive
	AND E.EntityID = @EntityID
	
	END TRY
	BEGIN CATCH
		INSERT INTO DataImportErrorLog
		(
			ImportType, ErrorProcedure, ErrorMessage, ErrorLine, ErrorNumber, LogDate
		)
		SELECT
			'SupplierContact',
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