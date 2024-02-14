SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_DataImport_Job]
(
	@AccountNum varchar(50),
	@Projectname varchar(255),
	@JobCode varchar(100),
	@ProjectType nvarchar(4000),		-- Lookup 'JobType'
	@ProjectSubType nvarchar(4000),		-- Lookup 'JobSubType'
	@ProjectState nvarchar(4000),		-- Lookup 'ProjectState'
	@ProjPriority nvarchar(4000),		-- Lookup 'JobPriority'
	@Division nvarchar(4000),			-- Lookup 'divisions'
	@Container nvarchar(4000),			-- LinkLookup 'stockcontainer'
	@projectmanager nvarchar(128),		-- Staff StaffID

	@JobDepartment varchar(4000),		-- Lookup 'Jobdepartment'

	@IsApproved varchar(4),				--bit
	@IsComplete varchar(4),				--bit	
	@IsDone varchar(4),					--bit
	@IsCanceled varchar(4),				--bit
	@isDefault varchar(4),				--bit 
	@CreatedBy nvarchar(128),			-- Users 'UserID'

	@CustomerDueDate varchar(16), 
	@DateStart varchar(16),
	@DateEnd varchar(16),
	@DateAdded varchar(16),
	@DateCompleted varchar(16),
	@DateModified varchar(16), 
	@ModifiedBy varchar(255), 
	@CompletionNotes varchar(8000), 
	@ReleaseDate varchar(16),	
	@SignOffDate varchar(16),
	@SignOffContactNo varchar(250),
	@SignOffComments varchar(250),
	@Period int,						--months	
	@ProjectNotes varchar(8000), 	
	@ClientPO varchar(500),
	@ProjectNum varchar(50), 
	@DateManufactured varchar(16)
)
AS
BEGIN

DECLARE @EntityID bigint = 
	(
		SELECT TOP 1
			EntityID 
		FROM Entity
		WHERE @AccountNum = accountnum
	)
IF @EntityID IS NULL
OR @ProjectType IS NULL
OR @Division IS NULL
BEGIN
	INSERT INTO DataImportErrorLog
	(
		ImportType, ErrorMessage, LogDate
	) 
	SELECT 
		'Job', 
		('Company with account number "' + ISNULL(@accountnum, 'NULL') + '" does not exist or is invalid, or project type "' + ISNULL(@ProjectType, 'NULL') + '" is invalid. Division "' + @Division + '".'),
		GETDATE();
	RETURN;
END;	

BEGIN TRY
	BEGIN TRANSACTION;
	
	SET @projectmanager = REPLACE(@projectmanager, ' ', '')
	SET @CreatedBy = REPLACE(@CreatedBy, ' ', '')

	-- Lookup Inserts
	IF NOT EXISTS
		(
			SELECT 1
			FROM Lookup
			WHERE Class = 'JobType'
			AND [Value] = @ProjectType
		) 
		AND @ProjectType IS NOT NULL
		BEGIN
			INSERT INTO Lookup
			(
				[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault
			)
			SELECT
				@ProjectType, 
				'JobType', 
				1, 
				1, 
				0;		
		END;

	DECLARE @ProjectTypeID int =
	(
		SELECT TOP 1
			LookupID
		FROM Lookup
		WHERE Class = 'JobType' 
		AND [Value] = @ProjectType
	)

		IF NOT EXISTS
		(
			SELECT 1
			FROM LinkLookup
			WHERE Class = 'JobSubType'
			AND [Value] = @ProjectSubType
		) 
		AND @ProjectTypeID IS NOT NULL
		AND @ProjectSubType IS NOT NULL
		BEGIN
			INSERT INTO LinkLookup
			(
				[Value], Class, LinkedTo
			)
			SELECT
				@ProjectSubType,
				'JobSubType',
				@ProjectTypeID;
		END;

	DECLARE @ProjectSubTypeID int =
	(
		SELECT TOP 1
			LinkLookupID
		FROM LinkLookup
		WHERE Class = 'JobSubType' 
		AND [Value] = @ProjectSubType
	)

	DECLARE @ProjectStateID int =
	(
		SELECT TOP 1
			LookupID
		FROM Lookup
		WHERE Class = 'ProjectState' 
		AND [Value] = @ProjectState
	)

	DECLARE @ProjPriorityID int =
	(
		SELECT TOP 1
			LookupID
		FROM Lookup
		WHERE Class = 'JobPriority' 
		AND [Value] = @ProjPriority
	)

	DECLARE @DivisionID int =
	(
		SELECT TOP 1
			LookupID
		FROM Lookup
		WHERE Class = 'divisions' 
		AND [Value] = @Division
	)

	DECLARE @JobDepartmentID int =	
	(
		SELECT TOP 1
			LookupID
		FROM Lookup
		WHERE Class = 'Jobdepartment' 
		AND [Value] = @JobDepartment
	)

	DECLARE @ContainerID int =	
	(
		SELECT TOP 1
			LinkLookupID
		FROM LinkLookup
		WHERE Class = 'stockcontainer' 
		AND [Value] = @Container
	)

	DECLARE @projectmanagerID int =	
	(
		SELECT TOP 1
			StaffID
		FROM Staff
		WHERE REPLACE(FullName, ' ', '') = @projectmanager
		OR REPLACE((Firstname + Surname), ' ', '') = @projectmanager
	)

	DECLARE @CreatedByID int =
	(
		SELECT TOP 1
			UserID
		FROM Users
		WHERE REPLACE(Username, ' ', '') = @CreatedBy
		OR REPLACE((Firstname + Surname), ' ', '') = @CreatedBy
	)


	SET @IsApproved =
		CASE 
			WHEN @IsApproved = 'Yes' THEN 1
			WHEN @IsApproved = 'No' THEN 0
			WHEN @IsApproved = 'Y' THEN 1
			WHEN @IsApproved = 'N' THEN 0
			WHEN @IsApproved = 1 THEN 1
			ELSE 0
		END;

	SET @IsComplete =
		CASE 
			WHEN @IsComplete = 'Yes' THEN 1
			WHEN @IsComplete = 'No' THEN 0
			WHEN @IsComplete = 'Y' THEN 1
			WHEN @IsComplete = 'N' THEN 0
			WHEN @IsComplete = 1 THEN 1
			ELSE 0
		END;

	SET @IsDone =
		CASE 
			WHEN @IsDone = 'Yes' THEN 1
			WHEN @IsDone = 'No' THEN 0
			WHEN @IsDone = 'Y' THEN 1
			WHEN @IsDone = 'N' THEN 0
			WHEN @IsDone = 1 THEN 1
			ELSE 0
		END;


	SET @IsCanceled =
		CASE 
			WHEN @IsCanceled = 'Yes' THEN 1
			WHEN @IsCanceled = 'No' THEN 0
			WHEN @IsCanceled = 'Y' THEN 1
			WHEN @IsCanceled = 'N' THEN 0
			WHEN @IsCanceled = 1 THEN 1
			ELSE 0
		END;

	SET @isDefault =
		CASE 
			WHEN @isDefault = 'Yes' THEN 1
			WHEN @isDefault = 'No' THEN 0
			WHEN @isDefault = 'Y' THEN 1
			WHEN @isDefault = 'N' THEN 0
			WHEN @isDefault = 1 THEN 1
			ELSE 0
		END;


----------------------------
	INSERT INTO Projects
	(
		EntityID, ProjectName, JobCode, ProjectTypeID, ProjectSubTypeID, ProjectStateID, ProjPriority, DivID, ContainerID, ProjectManagerID, JobDepartmentID,
		isJob, IsApproved, IsComplete, IsDone, IsCanceled, isDefault, CreatedBy,CustomerDueDate, DateStart, DateEnd, DateAdded, DateCompleted, DateModified,
		ModifiedBy, CompletionNotes, ReleaseDate, SignOffDate, SignOffContactNo, SignOffComments, [Period], ProjectNotes, ClientPO, ProjectNum, DateManufactured
	)
	SELECT
		@EntityID,
		@Projectname,
		@JobCode,
		@ProjectTypeID,			
		@ProjectSubTypeID,		
		@ProjectStateID,		
		@ProjPriorityID,		
		@DivisionID,			
		@ContainerID,			
		@projectmanagerID,		
		@JobDepartmentID,		
		1,				
		@IsApproved,			
		@IsComplete,			
		@IsDone, 
		@IsCanceled,			
		@isDefault,				
		@CreatedByID,			
		@CustomerDueDate, 
		@DateStart,
		@DateEnd,
		@DateAdded,
		@DateCompleted,
		@DateModified, 
		@ModifiedBy, 
		@CompletionNotes, 
		@ReleaseDate,	
		@SignOffDate,
		@SignOffContactNo,
		@SignOffComments,
		@Period,	
		@ProjectNotes, 	
		@ClientPO,
		@ProjectNum, 
		@DateManufactured

		COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		INSERT INTO DataImportErrorLog
		(
			ImportType, ErrorProcedure, ErrorMessage, ErrorLine, ErrorNumber, LogDate
		)
		SELECT
			'Job',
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