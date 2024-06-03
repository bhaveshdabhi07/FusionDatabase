SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_TIMESHEET_LIST]
(
	@Start int,
	@Length int,        
	@SortBy int,        
	@SortOrder varchar(8000),        
	@RoleID int,        
	@UserID int,        
	@StaffID int,        
	@IsAdmin bit,        
	@IsClient bit,        
	@EntityID int,        
	@IsRestrict bit,        
	@FromDate datetime,        
	@ToDate datetime,        
	@CompanyName varchar(8000),        
	@ProjectName varchar(8000),        
	@ProjectID int,        
	@ModuleName varchar(8000),        
	@UserName varchar(8000),        
	@ReferenceNo varchar(8000),        
	@Statuses varchar(8000),        
	@BillingStatusIDs varchar(8000),        
	@Tks varchar(8000),        
	@SubTks varchar(8000),    
	@UserIDArray varchar(8000),
	@PageType nvarchar(4000),
	@BillPeriodStart datetime,        
	@BillPeriodEnd datetime,
	@Divisions varchar(8000),
	@SystemID varchar(8000)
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
	@Tasks varchar(8000),							-- SELECT generaldescription FROM ClientActivityListItem
	@SubTasks varchar(8000),						-- SELECT description FROM ClientActivityListItem
	@UserIDArray varchar(8000),						-- SELECT foruserid FROM DevAppointment
	@PageType varchar(64) = 'ProjectStatus',		-- ClassType select * from StatusViewColumn WHERE ClassType LIKE '%proj%'
	@BillPeriodStart datetime,						-- Timesheet timesheetdate
	@BillPeriodEnd datetime,						-- Timesheet timesheetdate
	@Divisions varchar(8000),						-- Projects DivID
	@SystemID varchar(8000)							-- Timesheet TimesheetID
*/

IF @Length = -1 Set @Length = 2147483646
--IF @Length = -1 Set @Length = 1000 --ISNUMERIC change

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

-- ID selection

IF(@IsAdmin <> 1)
BEGIN
	CREATE TABLE #TSID
	(
		ID int
	)
	INSERT INTO #TSID(ID)										-- Add user's timesheets
	SELECT
		TimesheetID 
	FROM Timesheet
	WHERE DeveloperID = @UserID
	AND TimesheetDate BETWEEN @FromDate AND @ToDate
	OR (@FromDate IS NULL AND @ToDate IS NULL)

	IF (@IsRestrict = 1)										-- Add project manager's project timesheets
		BEGIN
			INSERT INTO #TSID(ID)
			SELECT  
				TimesheetID 
			FROM Timesheet 
			WHERE ProjectID IN
			(
				SELECT
					ProjectID
				FROM ProjectManagers
				WHERE StaffID = @StaffID
			)
			AND TimesheetDate BETWEEN @FromDate AND @ToDate
			OR (@FromDate IS NULL AND @ToDate IS NULL)
		END

	IF @IsClient = 1											-- Add client user's company timesheets
		BEGIN
			INSERT INTO #TSID(ID)
			SELECT
				TimesheetID 
			FROM Timesheet T
			WHERE @EntityID = EntityID
			AND TimesheetDate BETWEEN @FromDate AND @ToDate
			OR (@FromDate IS NULL AND @ToDate IS NULL)
		END

	IF @UserID IN (SELECT UserID FROM OnlineTimesheetApproval) -- Add approver's additional timesheets
		BEGIN
			INSERT INTO #TSID(ID)
			SELECT
				TimesheetID 
			FROM Timesheet
			WHERE DeveloperID IN
			(
				SELECT 
					ForuserID
				FROM OnlineTimesheetApproval 
				WHERE UserID = @UserID
			)
			AND TimesheetDate BETWEEN @FromDate AND @ToDate
			OR (@FromDate IS NULL AND @ToDate IS NULL)
		END	

	
	-- Non-admin select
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
		NULL AS ProjectManagerIDs, -- Currently unused
		STUFF
	    (
			(SELECT CONCAT(',', SF.Firstname, ' ', SF.Surname , '~' , SF.StaffPicture)
	        FOR XML PATH ('')), 1, 1, '')  AS ManagerWithImages, -- I may have broken this, not sure yet.
		SFP.[Value] AS StaffPosition,
		BS.[Value] AS BillingStatus,
		ISNULL((SELECT ISNULL(Color, '#000000')	FROM StatusAttribute WHERE ForeignID = BS.LookupID), '#000000') AS BillingStatusColor,
		SF.StaffPicture AS StaffImage,
		SF.StaffNum AS EmployeeNo,
		DV.DevApptStatus AS DevApptStatusID,
		/*(
			TSL.IPAddress + ' | ' + (ISNULL(ec.FirstName, '') + ' ' + ISNULL(ec.Surname, '')) + ' | ' + CONVERT(varchar, TSL.[Date], 120)
		)AS OnlineAuthorize, --??? cte pre process?*/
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
		) AS TSDocument, -- ?
		(   
			SELECT TOP 1
				[Date]
	        FROM TimesheetStatusLog TSL
	        WHERE TSL.TimesheetID = TM.DevApptID
	        ORDER BY [Date] DESC
		) AS DateChanged,  -- ?
	
		ISNULL((SELECT TOP 1
	                                StatusColor
	                        FROM
	                                StatusViewColumn
	                        WHERE
	                                UserID = @UserId
	                                AND StatusID = DV.DevApptStatus
	                                AND isListStatus = 1
	                                AND ClassType = 'DevApptStatus'),
	                    ISNULL((SELECT TOP 1
	                                StatusColor
	                        FROM
	                                StatusViewColumn
	                        WHERE
	                                RoleID = @RoleID
	                                AND StatusID = DV.DevApptStatus
	                                AND isListStatus = 1
	                                AND ClassType = 'DevApptStatus'), '#000000'))
		AS StatusColor,-- ?
		FORMAT(DV.[Date], N'HH:mm') AS StartTime,
		FORMAT(DV.EndDate, N'HH:mm') AS EndTime,
		COUNT(TM.DevApptID) AS [RowCount]   
	FROM Timesheet TM
	LEFT JOIN DevAppointment DV
		ON TM.DevApptID = DV.DevApptID
	LEFT JOIN Projects PR
		ON TM.ProjectID = PR.ProjectID
	LEFT JOIN Modules MD
		ON TM.ModuleID = MD.ModuleID
	LEFT JOIN Users US
		ON DV.ForUserId = US.UserID
	LEFT JOIN Staff SF
		ON SF.StaffID = US.StaffID
	LEFT JOIN Entity EN 
		ON PR.EntityID = EN.EntityID
	LEFT JOIN ClientActivityListItem CLI
		ON DV.ClientActivityListItemID = CLI.ClientActivityListItemID
	LEFT JOIN ClientActivityList CL 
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
	LEFT JOIN (SELECT StaffID, FirstName, Surname FROM Staff) PST
		ON PM.StaffID = PST.StaffID
	LEFT JOIN (SELECT LookupID, [Value] FROM [Lookup]) DAS
		ON DV.DevApptStatus = DAS.LookupID
	LEFT JOIN (SELECT LookupID, [Value] FROM [Lookup]) PTY 
		ON PR.ProjectTypeID = PTY.LookupID
	LEFT JOIN (SELECT LookupID, [Value] FROM [Lookup]) SFP 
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
	WHERE TM.TimesheetID IN
	(
		SELECT 
			ID 
		FROM #TSID
	)     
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
		THEN [Status] 
	END ASC,        
	CASE 
		WHEN @SortBy = 9 AND @SortOrder = 'DESC'        
		THEN [Status] 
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
		THEN StartTime 
	END ASC,        
	CASE 
		WHEN @SortBy = 23 AND @SortOrder = 'DESC'        
		THEN StartTime 
	END DESC, 
	CASE 
		WHEN @SortBy = 24 AND @SortOrder = 'ASC'        
		THEN EndTime  
	END ASC,        
	CASE 
		WHEN @SortBy = 24 AND @SortOrder = 'DESC'        
		THEN EndTime 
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
	OFFSET	@Start ROWS
	FETCH NEXT @Length ROWS ONLY     


END		
ELSE
BEGIN

	-- Admin select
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
		NULL AS ProjectManagerIDs, -- Currently unused
		STUFF
	    (
			(SELECT CONCAT(',', SF.Firstname, ' ', SF.Surname , '~' , SF.StaffPicture)
	        FOR XML PATH ('')), 1, 1, '')  AS ManagerWithImages, --
		SFP.[Value] AS StaffPosition,
		BS.[Value] AS BillingStatus,
		ISNULL((SELECT ISNULL(Color, '#000000')	FROM StatusAttribute WHERE ForeignID = BS.LookupID), '#000000') AS BillingStatusColor,
		SF.StaffPicture AS StaffImage,
		SF.StaffNum AS EmployeeNo,
		DV.DevApptStatus AS DevApptStatusID,
		/*(
			TSL.IPAddress + ' | ' + (ISNULL(ec.FirstName, '') + ' ' + ISNULL(ec.Surname, '')) + ' | ' + CONVERT(varchar, TSL.[Date], 120)
		)AS OnlineAuthorize, */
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
		) AS TSDocument, -- 
		(   
			SELECT TOP 1
				[Date]
	        FROM TimesheetStatusLog TSL
	        WHERE TSL.TimesheetID = TM.DevApptID
	        ORDER BY [Date] DESC
		) AS DateChanged,  --
	
		ISNULL((SELECT TOP 1
	                                StatusColor
	                        FROM
	                                StatusViewColumn
	                        WHERE
	                                UserID = @UserId
	                                AND StatusID = DV.DevApptStatus
	                                AND isListStatus = 1
	                                AND ClassType = 'DevApptStatus'),
	                    ISNULL((SELECT TOP 1
	                                StatusColor
	                        FROM
	                                StatusViewColumn
	                        WHERE
	                                RoleID = @RoleID
	                                AND StatusID = DV.DevApptStatus
	                                AND isListStatus = 1
	                                AND ClassType = 'DevApptStatus'), '#000000'))
		AS StatusColor, --reveiw
		FORMAT(DV.[Date], N'HH:mm') AS StartTime,
		FORMAT(DV.EndDate, N'HH:mm') AS EndTime
	FROM Timesheet TM
	LEFT JOIN DevAppointment DV
		ON TM.DevApptID = DV.DevApptID
	LEFT JOIN Projects PR
		ON TM.ProjectID = PR.ProjectID
	LEFT JOIN Modules MD
		ON TM.ModuleID = MD.ModuleID
	LEFT JOIN Users US
		ON DV.ForUserId = US.UserID
	LEFT JOIN Staff SF
		ON SF.StaffID = US.StaffID
	LEFT JOIN Entity EN 
		ON PR.EntityID = EN.EntityID
	LEFT JOIN ClientActivityListItem CLI
		ON DV.ClientActivityListItemID = CLI.ClientActivityListItemID
	LEFT JOIN ClientActivityList CL 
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
	LEFT JOIN (SELECT StaffID, FirstName, Surname FROM Staff) PST
		ON PM.StaffID = PST.StaffID
	LEFT JOIN (SELECT LookupID, [Value] FROM [Lookup]) DAS
		ON DV.DevApptStatus = DAS.LookupID
	LEFT JOIN (SELECT LookupID, [Value] FROM [Lookup]) PTY 
		ON PR.ProjectTypeID = PTY.LookupID
	LEFT JOIN (SELECT LookupID, [Value] FROM [Lookup]) SFP 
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
	/*LEFT JOIN
	(
		SELECT
			TimesheetID,
			OnlineApprover,
			IPAddress,    
			MAX([Date]) AS MostRecentDate
		FROM TimesheetStatusLog TL
		LEFT JOIN (SELECT EntityContactID, Firstname, Surname FROM EntityContact) EC
			ON TL.OnlineApprover = EC.EntityContactID 
		WHERE [Date] = 
			(
				SELECT MAX([Date])
				FROM TimesheetStatusLog
				WHERE TimesheetID = TL.TimesheetID
			)
		GROUP BY TimesheetID, OnlineApprover, IPAddress
	) TSL
		ON TSL.TimesheetID = TM.DevApptID*/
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
		THEN [Status] 
	END ASC,        
	CASE 
		WHEN @SortBy = 9 AND @SortOrder = 'DESC'        
		THEN [Status] 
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
		THEN StartTime 
	END ASC,        
	CASE 
		WHEN @SortBy = 23 AND @SortOrder = 'DESC'        
		THEN StartTime 
	END DESC, 
	CASE 
		WHEN @SortBy = 24 AND @SortOrder = 'ASC'        
		THEN EndTime  
	END ASC,        
	CASE 
		WHEN @SortBy = 24 AND @SortOrder = 'DESC'        
		THEN EndTime 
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
	OFFSET	@Start ROWS
	FETCH NEXT @Length ROWS ONLY     

END


-- Calculate timesheet totals      
 
DECLARE @StatusTotals table        
(        
	[StatusID] int,        
	[Value] decimal(18,2),        
	[Status] varchar(8000),        
	[Count] int,        
	[Color] varchar(100),        
	[Position] int        
)     


-- Hours based on timesheet status 

INSERT INTO @StatusTotals
(
	[StatusID], [Value], [Status], [Count]
)
SELECT 
	DA.DevApptStatus, 
	SUM(ISNULL(TS.HoursDone,0)) AS [Value], 
	DS.[Value] AS [Status], 
	COUNT(DA.DevApptStatus) AS [RecCount]
FROM (SELECT LookupID, [Value] FROM [Lookup] WHERE Class = 'DevApptStatus') DS
LEFT JOIN (SELECT DevApptID, DevApptStatus FROM DevAppointment) DA
	ON DA.DevApptStatus = DS.LookupID
LEFT JOIN (SELECT DevApptID, HoursDone FROM Timesheet) TS
	ON TS.DevApptID = DA.DevApptID
WHERE
(
	(
		SELECT COUNT(*) 
		FROM @TimesheetStatus
	) = 0
	OR DS.LookupID IN (SELECT StatusID FROM @TimesheetStatus)
)
GROUP BY DA.DevApptStatus, DS.[Value]


-- Total time

INSERT INTO @StatusTotals ([StatusID], [Value], [Status], [Count])        
SELECT 
	0, 
	SUM(ISNULL(TS.HoursDone, 0)) AS [Value],
	'Total Time', 
	COUNT(TS.NeedInvoice) AS [RecCount]
FROM
(SELECT DevApptID, HoursDone, NeedInvoice FROM Timesheet) TS


-- Overtime:

DECLARE @TSStats table
(
	ID varchar(50),        
	StaffID int,        
	UserID int,        
	BU varchar(2000),        
	StaffMember varchar(2000),        
	StartDate date,        
	Teminated date,        
	minHrs float,        
	BillHrs float,        
	NonBillHrs float,        
	TOHrs float,        
	TravelHrs float,        
	TotalHrs float,        
	Variance float,        
	OTHrs float,        
	OTAvg float,        
	Util float,        
	Ratio float        
)
INSERT INTO @TSStats
EXEC [SP_API_RPT_TimesheetUtilization] @UserID, @FromDate, @ToDate, '', '', '', '', '', '', 0


DELETE
FROM @TSStats 
WHERE UserID NOT IN
(
	SELECT 
		DeveloperID
	FROM Timesheet 
	WHERE TimesheetID 
	IN(SELECT ID FROM #TSID)
)        
   
        
-- Overtime hours

INSERT INTO @StatusTotals
(
	[StatusID], [Value], [Status], [Count]
)
SELECT
	-1,
	SUM(ISNULL(T.OTHrs, 0)) AS [Value],
	'Total Overtime Hours',
	0 AS [RecCount]
FROM @TSStats T


-- Standard hours

INSERT INTO @StatusTotals
(
	[StatusID], [Value], [Status], [Count]
)
SELECT 
	-2,
	SUM(ISNULL(T.TotalHrs,0) - ISNULL(T.OTHrs,0) - ISNULL(T.TOHrs,0) - ISNULL(T.TravelHrs,0)) AS [Value],
	'Total Standard Hours',
	0 AS [RecCount]
FROM @TSStats T


-- Travel hours
INSERT INTO @StatusTotals
(
	[StatusID], [Value], [Status], [Count]
)        
SELECT
	-3, SUM(ISNULL(T.TravelHrs, 0)) AS [Value],
	'Total Travel Hours',
	0 as [RecCount]
FROM @TSStats T


DECLARE @StatusViewColumn table
(        
	StatusID int,
	Color nvarchar(4000),
	Position int
)        
INSERT INTO @StatusViewColumn
SELECT
	StatusID,
	StatusColor,
	Position 
FROM StatusViewColumn
WHERE UserID = @UserID
AND ClassType = @PageType
AND isListStatus = 1
AND ISNULL(isHidden, 0) <> 1
     
	 
DECLARE @UserCount int = 0
SET @UserCount = (SELECT COUNT(*) FROM @StatusViewColumn)
IF @UserCount = 0
BEGIN
	INSERT INTO @StatusViewColumn
	SELECT
		StatusID,
		StatusColor,
		Position 
	FROM StatusViewColumn
	WHERE RoleID = @RoleID
	AND ClassType = @PageType
	AND isListStatus = 1
	AND ISNULL(isHidden, 0) <> 1
END


--Set colours and positions:

UPDATE @StatusTotals
SET
	Position = ISNULL(SVC.Position, -10),
	Color = ISNULL(SVC.Color ,'#000000')
FROM @StatusTotals ST
LEFT JOIN @StatusViewColumn SVC
	ON ST.StatusID = SVC.StatusID

DELETE
FROM @StatusTotals
WHERE Position = -10
SELECT 
	StatusID,
	ISNULL([Value], 0) [Value],
	[Status],
	ISNULL([Count], 0) [Count],
	Color,
	Position
FROM @StatusTotals
ORDER BY Position


--Timesheet graph totals:        

SELECT
	StaffMember AS [Username],
	CAST(SUM(ISNULL(T.TotalHrs,0) - isnull(T.OTHrs,0) - ISNULL(T.TOHrs,0) - ISNULL(T.TravelHrs,0)) AS decimal(18,2)) AS [StandardHours],
	CAST(SUM(ISNULL(T.OTHrs,0)) AS decimal(18,2)) AS [OvertimeHours]
FROM @TSStats T
GROUP BY [StaffMember]

IF OBJECT_ID('tempdb..#TSID') IS NOT NULL
BEGIN
    DROP TABLE #TSID
END
GO