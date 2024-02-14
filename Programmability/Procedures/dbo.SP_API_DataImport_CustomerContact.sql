SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_DataImport_CustomerContact]
(
	@AccountNum varchar(100),
	@FirstName varchar(100),
	@Surname varchar(100),
	@Initials nvarchar(255),
	@Title nvarchar(255),
	@Gender nvarchar(255),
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

BEGIN
	
	-- Set EntityID from AccountNumber.

	DECLARE @EntityID int = 
		(	
			SELECT TOP 1
				EntityID 
			FROM Entity 
			WHERE IsSupplier = 0 
			AND accountnum = @AccountNum					
		);


	--Set Division.

SET @Division = 
ISNULL(
		(
			SELECT TOP 1 
				LookupID 
			FROM Lookup 
			WHERE Class = 'Divisions' 
			AND [Value] = @Division
		),
		(
			SELECT TOP 1 
				DivisionID
			FROM EntityDivision
			WHERE EntityID =
			(		
				SELECT TOP 1 
					EntityID 
				FROM Entity 
				WHERE @AccountNum = accountnum
			)
		)
	 )

	 -- Check if record is valid.

IF @EntityID IS NULL
OR @FirstName IS NULL
BEGIN
	INSERT INTO DataImportErrorLog
	(
		ImportType, ErrorMessage, LogDate
	) 
	SELECT 
		'CustomerContact', 
		('AccountNumber "' + ISNULL(@accountnum, 'NULL') + '" does not exist or is invalid. Firstname: ' + ISNULL(@FirstName, 'NULL')),
		GETDATE();
			RETURN;
END;

BEGIN TRY

	BEGIN TRANSACTION;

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
	
		-- Valid Email Check

		IF (@Email NOT LIKE '%_@_%._%' OR
			@Email LIKE '%[^a-zA-Z0-9@._]%')
		BEGIN
			SET @Email = NULL;
		END;

		--Set LookupIDs from Values.

		SET @Title =	
		(	
			SELECT TOP 1
				LookupID 
			FROM Lookup 
			WHERE Class = 'Title'
			AND [Value] = @Title
		);
	
		SET @Gender =	
		(	
			SELECT TOP 1
				LookupID
			FROM Lookup 
			WHERE Class = 'Gender'
			AND [Value] = @Gender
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

		SET @IsDefault =
		CASE 
			WHEN @IsDefault = 'Yes' THEN 1
			WHEN @IsDefault = 'No' THEN 0
			WHEN @IsDefault = 'Y' THEN 1
			WHEN @IsDefault = 'N' THEN 0
			WHEN @IsDefault = 1 THEN 1
			ELSE 0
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
			@Title, 
			@Initials, 
			@Phone1, 
			@Cell, 
			@Email, 
			@Fax, 
			@Notes, 
			GETDATE(),
			GETDATE(), 
			@Gender, 
			@Inactive, 
			@IsDefault
	
		
		--EntityContactDivision insert.
		
		INSERT INTO EntityContactDivision
		(
			EntitycontactID, DivisionID
		)
		SELECT TOP 1
			EC.EntityContactID, 
			@Division
		FROM EntityContact EC
		LEFT JOIN Entity E
			ON E.EntityID = EC.EntityID
		WHERE 
			EC.FirstName = @FirstName
		AND EC.Surname = @Surname
		AND EC.InActive = @Inactive
		AND E.EntityID = @EntityID
	
		COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		INSERT INTO DataImportErrorLog
		(
			ImportType, ErrorProcedure, ErrorMessage, ErrorLine, ErrorNumber, LogDate
		)
		SELECT
			'CustomerContact',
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