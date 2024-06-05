ALTER PROCEDURE [dbo].[SP_Timesheet_List]
(
	@Start int,
	@Length int,
	@SortBy int,
	@SortOrder varchar(4),
	@RoleID int,
	@UserID int,
	@StaffID int,
	@IsAdmin bit,
	@IsClient bit,
	@EntityID int,
	@IsRestrict bit,
	@FromDate datetime,
	@ToDate datetime,
	@CompanyName nvarchar(255),
	@ProjectName varchar(255),
	@ProjectID int,
	@ModuleName varchar(300),
	@UserName nvarchar(50),
	@ReferenceNo varchar(8000),
	@Statuses varchar(8000),
	@BillingStatusIDs varchar(8000),
	@Tasks varchar(255),
	@SubTasks varchar(8000),
	@UserIDArray varchar(8000),
	@PageType nvarchar(50),
	@BillPeriodStart datetime,
	@BillPeriodEnd datetime,
	@Divisions varchar(1024), 
	@SystemID varchar(1024)
)        
AS    

/*
	Created by			:	Werner Feyerabend 
	Created date		:	2024/05/28
	Last modified by	:	Werner Feyerabend
	Last modified		:	2024/05/28
	Changes				:	Rewrote entire SP for performance and clarity and to allow project manager restriction function to work.
*/

/*-- Testing Params

DECLARE
	@Start int = 0,
	@Length int = 1000,        
	@SortBy int = 11,        
	@SortOrder varchar(4) = 'DESC',        
	@RoleID int = 1,								-- select RoleID from StatusViewColumn WHERE ClassType LIKE '%proj%'
	@UserID int = 318,								-- "User running the report"
	@StaffID int = 573,        
	@IsAdmin bit = 0,        
	@IsClient bit = 0,        
	@EntityID int = 0, --???        
	@IsRestrict bit = 1,        
	@FromDate datetime = '2020-09-20',        
	@ToDate datetime = '2024-04-20',        
	@CompanyName nvarchar(255),						-- Entity Company
	@ProjectName varchar(255),						-- SELECT ProjectName FROM Projects
	@ProjectID int,									-- SELECT ProjectID FROM Timesheet 
	@ModuleName varchar(300),						-- SELECT ModuleName FROM Modules
	@UserName nvarchar(128),						-- Staff firstname + ' ' + staff surname
	@ReferenceNo varchar(1000),						-- SELECT GeneralDescription FROM DevAppointment  
	@Statuses nvarchar(1000),						-- DevApptStatus lookup
	@BillingStatusIDs varchar(8000),				-- needinvoice from timesheet (bit)
	@Tasks varchar(255),							-- SELECT generaldescription FROM ClientActivityListItem
	@SubTasks varchar(8000),						-- SELECT description FROM ClientActivityListItem
	@UserIDArray varchar(8000),						-- SELECT foruserid FROM DevAppointment
	@PageType nvarchar(50) = 'ProjectStatus',		-- ClassType select * from StatusViewColumn WHERE ClassType LIKE '%proj%'
	@BillPeriodStart datetime,						-- Timesheet timesheetdate
	@BillPeriodEnd datetime,						-- Timesheet timesheetdate
	@Divisions varchar(8000),						-- Projects DivID
	@SystemID varchar(8000)							-- Timesheet TimesheetID
*/

IF @Length = -1 SET @Length = 8388608

SET @StaffID = 
(
	SELECT
		StaffID
	FROM Users
	WHERE UserID = @UserID
)

DECLARE @TimesheetStatus TABLE
(
	StatusID int
)
INSERT INTO @TimesheetStatus
SELECT 
	LookupID
FROM ClientUserConfig 
WHERE [Type] = 'TimesheetStatusFilter' 
AND UserID = @UserID

SET @FromDate = CONVERT(VARCHAR, @FromDate, 111) + ' 00:00:00'
SET @ToDate = DATEADD(DAY, 1, @ToDate)

--Getting relevant IDs for timesheet select

CREATE TABLE #TSID(ID int)

-- User's timesheets

INSERT INTO #TSID(ID)
SELECT
	TimesheetID 
FROM Timesheet
WHERE DeveloperID = @UserID
	OR (@IsAdmin =  1)
	AND (TimesheetDate BETWEEN @FromDate AND @ToDate 
		OR (@FromDate IS NULL AND @ToDate IS NULL))
	

-- Project manager's project timesheets

INSERT INTO #TSID(ID)
SELECT  
	TimesheetID 
FROM Timesheet T
LEFT JOIN ProjectManagers PM
	ON T.ProjectID = PM.ProjectID
	AND PM.StaffID = @StaffID
WHERE T.ProjectID IS NOT NULL
	AND (TimesheetDate BETWEEN @FromDate AND @ToDate
		OR (@FromDate IS NULL AND @ToDate IS NULL))
	AND (@IsRestrict = 1 
		OR @IsAdmin = 1)


-- Client user's company timesheets

INSERT INTO #TSID(ID)
SELECT
	TimesheetID 
FROM Timesheet T
WHERE EntityID = @EntityID
	AND (TimesheetDate BETWEEN @FromDate AND @ToDate 
		OR (@FromDate IS NULL AND @ToDate IS NULL))
	AND (@IsClient = 1 
		OR @IsAdmin = 1)

-- Timesheet approver's relevant timesheets - Please check this logic

INSERT INTO #TSID(ID)
SELECT
	TimesheetID 
FROM Timesheet TS
LEFT JOIN OnlineTimesheetApproval TSA
	ON TS.DeveloperID = TSA.ForuserID
	AND TSA.UserID = @UserID
WHERE TS.DeveloperID IS NOT NULL 
AND (TimesheetDate BETWEEN @FromDate AND @ToDate
	OR (@FromDate IS NULL AND @ToDate IS NULL))
OR @IsAdmin = 1


SELECT
	NULL AS TotalHours,
	TM.EntityID AS EntityID,
	TM.DevApptID AS DevApptID,
	TM.OutOfSpec AS OutOfSpec,
	TM.NeedInvoice AS NeedInvoice,
	TM.TimesheetDate AS TimesheetDate,
	TM.DeveloperID AS DeveloperID,
	TM.ProjectID AS ProjectID,
	TM.ModuleID AS ModuleID,
	ProjectStatus AS ProjectStatus,
	HoursDone AS HoursDone,
	PR.ProjectTypeID AS ProjectTypeID,
	TM.EntityContactID AS EntityContactID,
	TM.InvoiceID AS InvoiceID,
	TM.JobTaskID AS JobTaskID,
	TM.JobTaskname AS JobTaskname,
	TM.Jobname AS Jobname,
	TM.Approved AS Approved,
	TM.Billed AS Billed,
	TM.InvoiceNo AS InvoiceNo,
	TM.CapturedDate AS CapturedDate,
	TM.Declined AS Declined,
	TM.UniqueGroupID AS UniqueGroupID,
	TM.TimesheetID AS TimesheetID,
	ISNULL(PR.ProjectName, '') AS ProjectName,
	MD.ModuleName AS ModuleName,
	ISNULL(SF.Firstname + ' ', '') + ISNULL(SF.Surname, '')  AS UserName,
	EN.Company AS EntityName,
	ISNULL(CLI.ClientActivityListID, 0) AS ClientActivityListID,
	ISNULL(CLI.ClientActivityListItemID, 0) AS ClientActivityListItemID,
	CL.GeneralDescription AS ClientActivityName,
	CLI.[Description] AS ClientActivityItemName,
	DV.Notes AS [Description],
	DV.GeneralDescription AS ReferenceNo,
	DAS.[Value] AS [Status],
	ISNULL(PR.ProjectNum, '') AS ProjectNum,
	PTY.[Value] AS ProjectType,
	CONCAT(PST.Firstname, ' ', PST.Surname, ' and ', PMCount, ' others.') AS ProjectManagers,
	NULL AS ProjectManagerIDs, --
	STUFF
	   (
		(SELECT CONCAT(',', SF.Firstname, ' ', SF.Surname , '~' , SF.StaffPicture)
	       FOR XML PATH ('')), 1, 1, '') AS ManagerWithImages, --
	SFP.[Value] AS StaffPosition,
	BS.[Value] AS BillingStatus,
	ISNULL((SELECT ISNULL(Color, '#000000')	FROM StatusAttribute WHERE ForeignID = BS.LookupID), '#000000') AS BillingStatusColor,
	SF.StaffPicture AS StaffImage,
	SF.StaffNum AS EmployeeNo,
	DV.DevApptStatus AS DevApptStatusID,
	(
		SELECT TOP 1
			IPAddress + ' | ' + (ISNULL(ec.FirstName, '') + ' ' + ISNULL(ec.Surname, '')) + ' | ' + CONVERT(VARCHAR, Date, 120)
		FROM TimesheetStatusLog
		LEFT JOIN EntityContact ec
			ON OnlineApprover = ec.EntityContactID
		WHERE TimesheetID = TM.DevApptID
		ORDER BY [Date] DESC
	)AS OnlineAuthorize,
	TM.[Location] AS [Location],
	(   
		SELECT 
			COUNT(*)
	       FROM EntityDocument ED
	       WHERE ED.TimesheetID = TM.TimesheetID
	) AS TSDocument,--
	(   
		SELECT TOP 1
			[Date]
	       FROM TimesheetStatusLog TSL
	       WHERE TSL.TimesheetID = TM.DevApptID
	       ORDER BY [Date] DESC
	) AS DateChanged,--
	ISNULL
	(
		(
			SELECT TOP 1
				StatusColor
	        FROM StatusViewColumn
	        WHERE UserID = @UserId
				AND StatusID = DV.DevApptStatus
				AND isListStatus = 1
				AND ClassType = 'DevApptStatus'
		),
	    ISNULL((SELECT TOP 1
	    StatusColor
	    FROM StatusViewColumn
		WHERE RoleID = @RoleID
			AND StatusID = DV.DevApptStatus
			AND isListStatus = 1
			AND ClassType = 'DevApptStatus'), '#000000'))
	AS StatusColor,--
	FORMAT(DV.[Date], N'HH:mm') AS StartTime,
	FORMAT(DV.EndDate, N'HH:mm') AS EndTime,
	COUNT(TM.DevApptID) AS [RowCount]   
FROM (SELECT DISTINCT ID FROM #TSID) TSID
LEFT JOIN 
(
	SELECT 
		TimesheetID,
		EntityID, 
		DevApptID, 
		OutOfSpec, 
		NeedInvoice, 
		TimesheetDate, 
		DeveloperID, 
		ProjectID, 
		ModuleID, 
		ProjectStatus,
		HoursDone,
		ProjectTypeID,
		EntityContactID,
		InvoiceID,
		JobTaskID,
		JobTaskname,
		Jobname,
		Approved,
		Billed,
		InvoiceNo,
		CapturedDate,
		Declined,
		UniqueGroupID,
		[Location]
	FROM Timesheet
) TM
	ON TM.TimesheetID = TSID.ID 
LEFT JOIN 
(
	SELECT
		DevApptID, 
		DevApptStatus,
		GeneralDescription,
		Notes,
		[Date],
		EndDate,
		ForUserID,
		ClientActivityListItemID
	FROM DevAppointment
) DV
	ON TM.DevApptID = DV.DevApptID
LEFT JOIN 
(
	SELECT 
		ProjectID,
		ProjectTypeID,
		ProjectName,
		ProjectNum,
		EntityID,
		DivID
	FROM Projects
) PR
	ON TM.ProjectID = PR.ProjectID
LEFT JOIN 
(
	SELECT 
		ModuleID, 
		ModuleName 
	FROM Modules
) MD
	ON TM.ModuleID = MD.ModuleID
LEFT JOIN 
(
	SELECT 
		UserID, 
		StaffID 
	FROM Users
) US
	ON DV.ForUserId = US.UserID
LEFT JOIN 
(
	SELECT 
		StaffID,
		Firstname,
		Surname,
		StaffPicture,
		StaffNum,
		Position,
		isActive
	FROM Staff
) SF
	ON SF.StaffID = US.StaffID
LEFT JOIN 
(
	SELECT 
		EntityID,
		Company
	FROM Entity 
) EN 
	ON PR.EntityID = EN.EntityID
LEFT JOIN 
(
	SELECT
		ClientActivityListItemID,
		ClientActivityListID,
		[Description]
	FROM ClientActivityListItem 
) CLI
	ON DV.ClientActivityListItemID = CLI.ClientActivityListItemID
LEFT JOIN 
(
	SELECT
		ClientActivityListID,
		GeneralDescription
	FROM ClientActivityList
) CL 
	ON CLI.ClientActivityListID = CL.ClientActivityListID
LEFT JOIN
(
	SELECT 
		MAX(StaffID) AS StaffID,
		projectID,
		COUNT(ProjectID) - 1 AS PMCount
	FROM ProjectManagers
	GROUP BY ProjectID
) PM
	ON TM.ProjectID = PM.ProjectID
LEFT JOIN 
(
	SELECT 
		StaffID, 
		FirstName, 
		Surname 
	FROM Staff
) PST
	ON PM.StaffID = PST.StaffID
LEFT JOIN 
(
	SELECT 
		LookupID, 
		[Value] 
	FROM [Lookup] 
	WHERE Class = 'DevApptStatus'
) DAS
	ON DV.DevApptStatus = DAS.LookupID
LEFT JOIN 
(
	SELECT 
		LookupID, 
		[Value] 
		FROM [Lookup]
) PTY 
	ON PR.ProjectTypeID = PTY.LookupID
LEFT JOIN 
(
	SELECT 
		LookupID, 
		[Value] 
	FROM [Lookup]
) SFP 
	ON SF.Position = SFP.LookupID
LEFT JOIN 
(
	SELECT 
		LookupID,
		[Value] 
	FROM [Lookup]
	WHERE Class = 'Billing Status'
	UNION ALL
	SELECT 0, 'Billable'
	UNION ALL
	SELECT 1, 'Non-Billable'
	UNION ALL
	SELECT 2, 'In Progress'
	UNION ALL
	SELECT 3, 'Overtime'
	UNION ALL
	SELECT 4, 'Non-Billable, No Cost'
) BS
	ON TM.NeedInvoice = BS.LookupID
WHERE 
	TM.TimesheetID IS NOT NULL
	AND (@BillPeriodStart IS NULL 
		OR CAST(TM.TimesheetDate as date) >= CAST(@BillPeriodStart as date))
	AND (@BillPeriodEnd IS NULL 
		OR CAST(TM.TimesheetDate as date) <= CAST(@BillPeriodEnd as date))
	AND (@EntityID IS NULL 
		OR ISNULL(@EntityID,0) IN (0, EN.EntityID))    
	AND (@CompanyName IS NULL 
		OR (ISNULL(EN.Company,'') LIKE  '%' + ISNULL(@CompanyName,'')  + '%'))        
	AND (@ProjectName IS NULL 
		OR (ISNULL(PR.ProjectName,'') LIKE '%' + ISNULL(@ProjectName, '')  + '%' 
		OR ISNULL(PR.ProjectNum,'') LIKE '%' + ISNULL(@ProjectName, '')  + '%'))       
	AND (ISNULL(@ProjectID,0) = 0 
		OR PR.ProjectID = @ProjectID)        
	AND (@ModuleName IS NULL OR ISNULL(MD.ModuleName,'') LIKE  '%' + ISNULL(@ModuleName,'')  + '%')        
	AND (@UserName IS NULL 
		OR ISNULL(SF.Firstname + ' ', '') + ISNULL(SF.Surname, '') LIKE '%' + ISNULL(@UserName, '')  + '%')
	AND (@ReferenceNo IS NULL 
		OR ISNULL(DV.GeneralDescription,'') LIKE '%' + ISNULL(@ReferenceNo, '')  + '%')        
	AND (@Statuses IS NULL 
		OR ISNULL(DAS.[Value],'') LIKE '%' + ISNULL(@Statuses, '') + '%')
	AND (CHARINDEX( ',' + CONVERT(varchar, ISNULL(TM.NeedInvoice,0)) + ',' , ',' + ISNULL(@BillingStatusIDs,'') + ',', 0) > 0 
		OR ISNULL(@BillingStatusIDs, '') = '')        
	AND (CHARINDEX( ',' + CONVERT(varchar, ISNULL(PR.DivID, 0)) + ',' , ',' + ISNULL(@Divisions,'') + ',', 0) > 0 
		OR ISNULL(@Divisions, '') = '')        
	AND (CHARINDEX( ',' + CONVERT(varchar, ISNULL(CL.GeneralDescription, 0)) + ',' , ',' + ISNULL(@Tasks, '') + ',', 0) > 0
		OR ISNULL(@Tasks, '') = '')        
	AND (CHARINDEX( ',' + CONVERT(varchar, ISNULL(CLI.[Description], 0)) + ',' , ',' + ISNULL(@SubTasks,'') + ',', 0) > 0 
		OR isnull(@SubTasks,'') = '')      
	AND (CHARINDEX( ',' + CONVERT(varchar, ISNULL(DV.foruserid,0)) + ',' , ',' + ISNULL(@UserIDArray,'') + ',', 0) > 0 
		OR ISNULL(@UserIDArray,'') = '') 
	AND (ISNULL(@SystemID, '') = ''
		OR CAST(TM.TimesheetID as varchar(500)) LIKE '%' + ISNULL(@SystemID, '') + '%') 
	AND SF.isActive = 1 
	AND TM.HoursDone IS NOT NULL 
ORDER BY      
	CASE
		WHEN @SortBy = 1 AND @SortOrder = 'ASC'        
		THEN EN.Company 
	END ASC,        
	CASE 
		WHEN @SortBy = 1 AND @SortOrder = 'DESC'        
		THEN EN.Company 
	END DESC,        
	CASE
		WHEN @SortBy = 2 AND @SortOrder = 'ASC'        
		THEN ISNULL(PR.ProjectName, '') 
	END ASC,        
	CASE 
		WHEN @SortBy = 2 AND @SortOrder = 'DESC'        
		THEN ISNULL(PR.ProjectName, '') 
	END DESC,        
	CASE 
		WHEN @SortBy = 3 AND @SortOrder = 'ASC'        
		THEN ModuleName 
	END ASC,        
	CASE 
		WHEN @SortBy = 3 AND @SortOrder = 'DESC'        
		THEN ModuleName 
	END DESC,        
	CASE
		WHEN @SortBy = 4 AND @SortOrder = 'ASC'        
		THEN CL.GeneralDescription 
	END ASC,        
	CASE 
		WHEN @SortBy = 4 AND @SortOrder = 'DESC'        
		THEN CL.GeneralDescription 
	END DESC,        
	CASE 
		WHEN @SortBy = 5 AND @SortOrder = 'ASC'        
		THEN CLI.[Description] 
	END ASC,        
	CASE 
		WHEN @SortBy = 5 AND @SortOrder = 'DESC'        
		THEN CLI.[Description] 
	END DESC,        
	CASE 
		WHEN @SortBy = 6 AND @SortOrder = 'ASC'        
		THEN DV.GeneralDescription 
	END ASC,        
	CASE 
		WHEN @SortBy = 6 AND @SortOrder = 'DESC'        
		THEN DV.GeneralDescription 
	END DESC,        
	CASE 
		WHEN @SortBy = 7 AND @SortOrder = 'ASC'        
	    THEN BS.[Value] 
	END ASC,        
	CASE 
		WHEN @SortBy = 7 AND @SortOrder = 'DESC'        
	    THEN BS.[Value] 
	END DESC,        
	CASE
		WHEN @SortBy = 8 AND @SortOrder = 'ASC'        
		THEN [Description] 
	END ASC,        
	CASE 
		WHEN @SortBy = 8 AND @SortOrder = 'DESC'        
		THEN [Description] 
	END DESC,        
	CASE 
		WHEN @SortBy = 9 AND @SortOrder = 'ASC'        
		THEN DAS.[Value]  
	END ASC,        
	CASE 
		WHEN @SortBy = 9 AND @SortOrder = 'DESC'        
		THEN DAS.[Value] 
	END DESC,        
	CASE 
		WHEN @SortBy = 10 AND @SortOrder = 'ASC'        
		THEN TimesheetDate 
	END ASC,        
	CASE WHEN @SortBy = 10 AND @SortOrder = 'DESC'        
		THEN TimesheetDate 
	END DESC,        
	CASE 
		WHEN @SortBy = 11 AND @SortOrder = 'ASC'        
	    THEN ISNULL(SF.Firstname + ' ', '') + ISNULL(SF.Surname, '')  
	END ASC,        
	CASE 
		WHEN @SortBy = 11 AND @SortOrder = 'DESC'        
		THEN ISNULL(SF.Firstname + ' ', '') + ISNULL(SF.Surname, '')  
	END DESC,        
	CASE 
		WHEN @SortBy = 12 AND @SortOrder = 'ASC'        
		THEN HoursDone 
	END ASC,        
	CASE 
		WHEN @SortBy = 12 AND @SortOrder = 'DESC'        
		THEN HoursDone 
	END DESC,        
	CASE 
		WHEN @SortBy = 14 AND @SortOrder = 'ASC'        
	    THEN PTY.[Value] 
	END ASC,        
	CASE 
		WHEN @SortBy = 14 AND @SortOrder = 'DESC'        
	    THEN PTY.[Value] 
	END DESC,        
	CASE 
		WHEN @SortBy = 15 AND @SortOrder = 'ASC'        
		THEN CONCAT(PST.Firstname, ' ', PST.Surname) 
	END ASC,        
	CASE 
		WHEN @SortBy = 15 AND @SortOrder = 'DESC'        
	    THEN CONCAT(PST.Firstname, ' ', PST.Surname) 
	END DESC,        
	CASE 
		WHEN @SortBy = 16 AND @SortOrder = 'ASC'        
		THEN SFP.[Value] 
	END ASC,        
	CASE 
		WHEN @SortBy = 16 AND @SortOrder = 'DESC'        
		THEN SFP.[Value] 
	END DESC, 
	CASE 
		WHEN @SortBy = 17 AND @SortOrder = 'ASC'        
		THEN SF.StaffNum  
	END ASC,        
	CASE 
		WHEN @SortBy = 17 AND @SortOrder = 'DESC'        
		THEN SF.StaffNum 
	END DESC,        
	/*CASE 
		WHEN @SortBy = 18 AND @SortOrder = 'ASC'        
		THEN OnlineAuthorize
		END ASC,        
	CASE 
		WHEN @SortBy = 18 AND @SortOrder = 'DESC'        
		THEN OnlineAuthorize 
		END DESC, */       
	CASE 
		WHEN @SortBy = 19 AND @SortOrder = 'ASC'        
		THEN TM.[Location]
	END ASC,        
	CASE
		WHEN @SortBy = 19 AND @SortOrder = 'DESC'        
		THEN TM.[Location] 
	END DESC,    
	CASE 
		WHEN @SortBy = 20 AND @SortOrder = 'ASC'        
		THEN TM.ProjectID
	END ASC,        
	CASE 
		WHEN @SortBy = 20 AND @SortOrder = 'DESC'        
		THEN TM.ProjectID 
	END DESC, 
	CASE 
		WHEN @SortBy = 22 AND @SortOrder = 'ASC'        
		THEN CapturedDate 
	END ASC,        
	CASE 
		WHEN @SortBy = 22 AND @SortOrder = 'DESC'        
		THEN CapturedDate 
	END DESC, 
	CASE 
		WHEN @SortBy = 23 AND @SortOrder = 'ASC'        
		THEN FORMAT(DV.[Date], N'HH:mm') -- StartTime
	END ASC,        
	CASE 
		WHEN @SortBy = 23 AND @SortOrder = 'DESC'        
		THEN FORMAT(DV.[Date], N'HH:mm')  -- StartTime
	END DESC, 
	CASE 
		WHEN @SortBy = 24 AND @SortOrder = 'ASC'        
		THEN FORMAT(DV.EndDate, N'HH:mm') -- EndTime  
	END ASC,        
	CASE 
		WHEN @SortBy = 24 AND @SortOrder = 'DESC'        
		THEN FORMAT(DV.EndDate, N'HH:mm') -- EndTime 
	END DESC, 
	CASE 
		WHEN @SortBy = 25 AND @SortOrder = 'ASC'        
		THEN TM.TimesheetID
	END ASC,        
	CASE 
		WHEN @SortBy = 25 AND @SortOrder = 'DESC'        
		THEN TM.TimesheetID 
	END DESC, 
	CASE 
		WHEN @SortBy = 0          
		THEN CapturedDate END DESC        
	OFFSET @Start ROWS
	FETCH NEXT @Length ROWS ONLY