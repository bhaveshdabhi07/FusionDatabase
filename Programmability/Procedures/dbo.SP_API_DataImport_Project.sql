SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_DataImport_Project]
(
	@AccountNum varchar(50),
	@Contact varchar(200),
	@Division nvarchar(4000),
	@ProjectName varchar(8000),
	@ProjectType nvarchar(4000),
	@ProjectState varchar(50),				--***Projects stateid = Projectstates table - Jobs stateID = ProjectState lookup
	@DateStart varchar(32),
	@DateEnd varchar(32),
	@DateAdded varchar(32),
	@UseDates varchar(8), 
	@ProjectNotes varchar(8000),
	--@CustomerSID							--NULL int customer survey id / quality controller
	@MangementNotes varchar(8000),
	@ProjPriority int = 329,
	@JobDepartment int = 26011,				--Business unit
	@projectsHrs varchar(8000),
	@PONum varchar(8000),
	@BillingStatus nvarchar(4000),			--Timesheet Billing Status
	@DoNotDisplay_Claims varchar(8),		--Display in claims module?
	@ProjectReportCategory nvarchar(4000),
	@IsComplete varchar(8),
	@ProjectManagers varchar(1024)
)
AS
BEGIN

SET @Contact = REPLACE(@Contact, ' ', '')

DECLARE @EntityID int =
ISNULL
(
	(SELECT TOP 1
		E.EntityID
	FROM Entity E
	LEFT JOIN EntityContact EC
		ON E.EntityID = EC.EntityID
	WHERE E.accountnum = @AccountNum
	AND EC.FirstName + EC.Surname = @Contact)
	,
	(SELECT TOP 1
		EntityID
	FROM Entity
	WHERE accountnum = @AccountNum)
)

DECLARE @EntityContactID int =
(
	SELECT TOP 1
		EntityContactID
	FROM EntityContact
	WHERE FirstName + Surname = @Contact
	AND EntityID = @EntityID
)

DECLARE @DivisionID int =
ISNULL
(
	(SELECT TOP 1
		LookupID
	FROM Lookup
	WHERE Class = 'divisions'
	AND [Value] = @Division)
	,
	(SELECT TOP 1
		LookupID
	FROM Lookup
	WHERE Class = 'divisions')
)

IF @EntityID IS NULL
OR @EntityContactID IS NULL
OR @DivisionID IS NULL
BEGIN
	INSERT INTO DataImportErrorLog
	(
		ImportType, ErrorMessage, LogDate
	) 
	SELECT 
		'Project', 
		'EntityID: ' + ISNULL(@EntityID, 'Company not found with the account number. ') + 
		'Company account number: ' + ISNULL(@accountnum, 'Account number required. ') +
		'Division: ' + ISNULL(@DivisionID, 'No divisions found.'),
		GETDATE();
	RETURN;
END;	

BEGIN TRY
	BEGIN TRANSACTION;

	IF NOT EXISTS
	(
		SELECT TOP 1 1
		FROM Lookup
		WHERE Class = 'ProjectTypes'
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
			'ProjectTypes', 
			1, 
			1, 
			0;	
	END;
	
	DECLARE @ProjectTypeID int =
	(
		SELECT TOP 1
			LookupID
		FROM Lookup
		WHERE Class = 'ProjectTypes'
		AND [Value] = @ProjectType
	)

	IF NOT EXISTS
	(
		SELECT TOP 1 1
		FROM Lookup
		WHERE Class = 'ProjPriority'
		AND [Value] = @ProjPriority
	) 
	AND @ProjPriority IS NOT NULL
	BEGIN
		INSERT INTO Lookup
		(
			[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault
		)
		SELECT
			@ProjPriority, 
			'ProjPriority', 
			1, 
			1, 
			0;	
	END;
	
	DECLARE @ProjPriorityID int =
	(
		SELECT TOP 1
			LookupID
		FROM Lookup
		WHERE Class = 'ProjPriority'
		AND [Value] = @ProjPriority
	)
	
	IF NOT EXISTS
	(
		SELECT TOP 1 1
		FROM Lookup
		WHERE Class = 'jobdepartment'
		AND [Value] = @JobDepartment
	) 
	AND @JobDepartment IS NOT NULL
	BEGIN
		INSERT INTO Lookup
		(
			[Value], Class, IsAllDiv, IsOnlineLookup, IsDefault, TempID
		)
		SELECT
			@JobDepartment, 
			'jobdepartment', 
			1, 
			1, 
			0,
			@EntityID;	
	END;

	DECLARE @JobDepartmentID int =
	(
		SELECT TOP 1
			LookupID
		FROM Lookup
		WHERE Class = 'jobdepartment'
		AND [Value] = @JobDepartment
	)

	IF NOT EXISTS
	(
		SELECT TOP 1 1
		FROM V_ProjectBillingStatus
		WHERE Val = @BillingStatus
	) 
	AND @BillingStatus IS NOT NULL
	BEGIN
		INSERT INTO V_ProjectBillingStatus
		(
			Val
		)
		SELECT
			@BillingStatus;
	END;
	
	DECLARE @BillingStatusID int =
	(
		SELECT TOP 1
			LookupID
		FROM V_ProjectBillingStatus
		WHERE Val = @BillingStatus
	)

	IF NOT EXISTS
	(
		SELECT TOP 1 1
		FROM V_ProjectReportCategoryID
		WHERE [Value] = @ProjectReportCategory
	) 
	AND @ProjectReportCategory IS NOT NULL
	BEGIN
		INSERT INTO V_ProjectReportCategoryID
		(
			[Value]
		)
		SELECT
			@ProjectReportCategory;
	END;
	
	DECLARE @ProjectReportCategoryID int =
	(
		SELECT TOP 1
			LookupID
		FROM V_ProjectReportCategoryID
		WHERE [Value] = @ProjectReportCategory
	)

	IF NOT EXISTS
	(
		SELECT TOP 1 1
		FROM ProjectState
		WHERE ProjectState = @ProjectState
	) 
	AND @ProjectState IS NOT NULL
	BEGIN
		INSERT INTO ProjectState
		(
			ProjectState
		)
		SELECT
			@ProjectState;
	END;
	
	DECLARE @ProjectStateID int =
	(
		SELECT TOP 1
			ProjectStateID
		FROM ProjectState
		WHERE ProjectState = @ProjectState
	)

	SET @DoNotDisplay_Claims =
		CASE 
			WHEN @DoNotDisplay_Claims = 'Yes' THEN 0
			WHEN @DoNotDisplay_Claims = 'No' THEN 1
			WHEN @DoNotDisplay_Claims = 'Y' THEN 0
			WHEN @DoNotDisplay_Claims = 'N' THEN 1
			WHEN @DoNotDisplay_Claims = 0 THEN 1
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

	SET @UseDates = 1;

	SET @DateStart = TRY_CONVERT(DATETIME, @DateStart, 101)
	SET @DateEnd = TRY_CONVERT(DATETIME, @DateEnd, 101)

	IF @DateStart IS NULL
	OR @DateEnd IS NULL 
	BEGIN
		SET @UseDates = 0;
	END;


	INSERT INTO Projects
	(
		EntityID, EntityContactID, ProjectName, DateStart, DateEnd, DateAdded, ProjectNotes, MangementNotes, ProjPriority, UseDates, JobDepartmentID, projectsHrs, 
		PONum, TimesheetBillingFormat, BillingStatusID, DoNotDisplay_Claims, ProjectReportCategoryID, ProjectStateID, IsComplete, ProjectTypeID
	)
	SELECT
		@EntityID,
		@EntityContactID,
		@ProjectName,
		@DateStart,
		@DateEnd,
		ISNULL(TRY_CONVERT(DATETIME, @DateAdded, 101), GETDATE()),
		@ProjectNotes,
		@MangementNotes,
		@ProjPriorityID,
		@UseDates,
		@JobDepartmentID,
		@projectsHrs,
		@PONum,
		0,
		@BillingStatusID,
		@DoNotDisplay_Claims,
		@ProjectReportCategoryID,
		@ProjectStateID,
		@IsComplete,
		@ProjectTypeID;
	

	DECLARE @ProjectID int = (SELECT MAX(ProjectID) FROM Projects)

	DECLARE @PrManager varchar(64)

	IF OBJECT_ID('#PrManagers', 'U') IS NOT NULL
	BEGIN
		DROP TABLE #PrManagers
	END;

	CREATE TABLE #PrManagers 
	(
		ProjectManager varchar(64)
	)

	INSERT INTO #PrManagers
	(
		ProjectManager
	)
	SELECT [Value] FROM STRING_SPLIT(@ProjectManagers, ',');

	DECLARE ValueCursor CURSOR FOR
	SELECT ProjectManager FROM #PrManagers;
	
	OPEN ValueCursor;
	FETCH NEXT FROM ValueCursor INTO @PrManager;

	WHILE @@FETCH_STATUS = 0
	BEGIN
		SET @PrManager =
		(
			SELECT TOP 1 
				StaffID 
			FROM Staff
			WHERE REPLACE(@PrManager, ' ', '') = REPLACE(FullName, ' ', '')
			OR REPLACE(@PrManager, ' ', '') = REPLACE((Firstname + Surname), ' ', '')
		)

		INSERT INTO ProjectManagers
		(
			ProjectID, StaffID
		)
		SELECT 
			@ProjectID,
			@PrManager

		FETCH NEXT FROM ValueCursor INTO @PrManager;
	END;

	CLOSE ValueCursor;
	DEALLOCATE ValueCursor;
	DROP TABLE #PrManagers

	COMMIT TRANSACTION;
END TRY
BEGIN CATCH
	INSERT INTO DataImportErrorLog
	(
		ImportType, ErrorProcedure, ErrorMessage, ErrorLine, ErrorNumber, LogDate
	)
	SELECT
		'Project',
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