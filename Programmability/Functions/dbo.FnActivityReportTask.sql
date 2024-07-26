SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[FnActivityReportTask]
(@UserID NVARCHAR(MAX), 
@IsAdmin INT, 
@DivID NVARCHAR(MAX), 
@AddedByID  NVARCHAR(MAX), 
@AssignedToID  NVARCHAR(MAX), 
@Description VARCHAR(100), 
@DateFrom DATETIME, 
@DateTo DATETIME, 
@DateType VARCHAR(100), 
@LeadDealName VARCHAR(100) , 
@JobDepartmentID  NVARCHAR(MAX),
@StartDate datetime,
@EndDate datetime,
@KeyList nvarchar(max))
RETURNS @ReturnTable TABLE (
	[key] varchar(max)COLLATE Latin1_General_CI_AS,
	[DivID] int null,
	[DateCreated] DateTime null,
	[Type] varchar(max)COLLATE Latin1_General_CI_AS null,
	[SubType] varchar(max)COLLATE Latin1_General_CI_AS null,
	[Description] varchar(max)COLLATE Latin1_General_CI_AS null,
	[Subject] varchar(max)COLLATE Latin1_General_CI_AS null,
	[Assignee] varchar(max)COLLATE Latin1_General_CI_AS null,
	[Next Date] varchar(max)COLLATE Latin1_General_CI_AS null,
	[Status] varchar(max)COLLATE Latin1_General_CI_AS null,
	[StatusColor] varchar(max)COLLATE Latin1_General_CI_AS null,
	[Created By] varchar(max)COLLATE Latin1_General_CI_AS null,
	[EntityID] int null,
	[EntityContactID] int null,
	[EntityContactIDStr] varchar(max)COLLATE Latin1_General_CI_AS null,
	[Perc] int null,
	[ID] int null,
	[StartDate] DateTime null,
	[EndDate] DateTime null,
	[AssignedTo] int null,
	[LeadName] varchar(max)COLLATE Latin1_General_CI_AS null,
	[DealName] varchar(max)COLLATE Latin1_General_CI_AS null,
	[CreatedBy] int null,
	[JobDepartment] int null,
	[IsCompleted] bit null,
	[Location] nvarchar(max)COLLATE Latin1_General_CI_AS,
	[EntityContactIDs] varchar(max)COLLATE Latin1_General_CI_AS null,
	[SubTypeID] int null,
	[LeadID] int null,
	[StaffID] int null,
	[ModuleDetails] nvarchar(50)
)
AS
---------------------------------------------------------------------
--Modified By	:	Bhavesh Dabhi
--Modified Date	:	2020/10/29
-- resolved report category filter issue for the normal user.
BEGIN


Declare @ReportCategories Table
(
  ReportCategory int
)

if(@UserID is not null and @IsAdmin != 1)
Begin
		Insert into @ReportCategories
		SELECT ReportCategoryID FROM UserReportCategories WHERE CharIndex(',' + convert(varchar,UserID) +',' ,  ',' + @UserID + ',') > 0
End
	insert into @ReturnTable (
		[key], 
		[CreatedBy], 
		[EntityID], 
		[EntityContactID], 
		[EntityContactIDStr], 
		[Type], 
		[SubType], 
		[AssignedTo], 
		[Description], 
		[Subject], 
		[DateCreated],
		[Next Date],
		[Status], 
		[StatusColor], 
		[DivID], 
		[Created By],
		[Assignee],
		[Perc],
		[ID],
		[StartDate],
		[EndDate],
		[LeadName],
		[DealName],
		[IsCompleted],
		[Location],
		[EntityContactIDs],
		[SubTypeID],
		[LeadID],
		[StaffID],
		[ModuleDetails]
	)
	 SELECT
            CONVERT(varchar, T.TaskReminderID) + '##Task', 
            T.createbyID, 
            EC.EntityID, 
            T.EntityContactID,
            ec.ContactName AS EntityContactIDStr, 
            'Task', 
            '', 
            ISNULL(DT2.DeveloperID, - (1 * DT1.NoOfAssignees)),
            T.TaskName, 
            '', 
            T.TaskDate, 
            T.TaskDate, 
            CONVERT(varchar, ISNULL(T.PercentageID, 0)) + '% completed', 
			'#000000' as StatusColor,
            T.DivID, 
            U.FirstName + ' ' + U.Surname,
            T.AssessmentID, 
            '' , 
            '' , 
            T.TaskDate, 
            T.DateCompleted ,
            '' as LeadName, 
            '' as DealName,
			CAST(0 as bit) as IsCompleted,
			'' as Location,
			 CAST(T.EntityContactID as varchar),
			 null as SubTypeID,
			 null as LeadID,
			 null as StaffID,
			 '' AS ModuleDetails
      FROM TaskReminder AS T 
      LEFT JOIN (SELECT EntityContactID, EntityID,FirstName +' '+Surname as ContactName FROM EntityContact) AS EC
            ON T.EntityContactID = EC.EntityContactID 
	  LEFT JOIN Entity e on e.EntityID = EC.EntityID
      LEFT JOIN (SELECT TaskReminderID, COUNT(DeveloperID) AS NoOfAssignees FROM DeveloperTasks GROUP BY TaskReminderID HAVING (COUNT(DeveloperID) > 1)) AS DT1 
            ON T.TaskReminderID = DT1.TaskReminderID 
      LEFT JOIN (SELECT TaskReminderID, DeveloperID FROM DeveloperTasks) AS DT2 
            ON T.TaskReminderID = DT2.TaskReminderID AND DT1.TaskReminderID IS NULL 
      LEFT JOIN (SELECT UserID, FirstName, Surname, StaffID FROM Users) AS U
            ON U.UserID = T.createbyID
      LEFT JOIN Staff S
            ON S.StaffID = U.StaffID 
            
      WHERE (@IsAdmin = 1 OR (T.DivID IN (SELECT DivisionID FROM UserDivisions WHERE CharIndex(',' + convert(varchar,UserID) +',' ,  ',' + @UserID + ',') > 0)
	  AND ((select COUNT(*) from @ReportCategories) = 0 OR e.ReportCategoryID IN (select ReportCategory from @ReportCategories)))) AND
	    (@DivID IS NULL OR CharIndex(',' + convert(varchar,T.DivID) +',' ,  ',' + @DivID + ',') > 0) AND
	   (@AddedByID IS NULL OR CharIndex(',' + convert(varchar,T.createbyID) +',' ,  ',' + @AddedByID + ',') > 0) AND
                  (@AssignedToID IS NULL OR CharIndex(',' + convert(varchar,DT2.DeveloperID) +',' ,  ',' + @AssignedToID + ',') > 0) AND
                  (T.TaskName LIKE '%' + @Description + '%' OR ISNULL(@Description,'') = '') AND
                  (ISNULL(@LeadDealName,'') = '') AND
                  (@JobDepartmentID IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @JobDepartmentID + ',') > 0) AND
                  ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(T.TaskDate as DATE) >= CAST(@DateFrom as DATE) AND CAST(T.TaskDate as DATE) <= CAST(@DateTo as DATE))) AND
                  ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(T.TaskDate as DATE) >= CAST(@StartDate as DATE) AND CAST(T.DateCompleted as DATE) <= CAST(@EndDate as DATE)))
				  AND (@KeyList IS NULL OR CharIndex(',' + convert(varchar,CONVERT(varchar, T.TaskReminderID) + '##Task') +',' ,  ',' + @KeyList + ',') > 0)
                   
      UNION ALL
                   
      SELECT 
            CONVERT(varchar, A.Actionid) + '##SubTask', 
            T.createbyID, 
            EC.EntityID, 
            T.EntityContactID, 
            '' AS EntityContactIDStr, 
            'Sub Task', 
            L.Value, 
            A.AssignedTo, 
            A.comments, 
            NULL , 
            T.TaskDate,
            A.nextactiondate, 
            CONVERT(varchar, ISNULL(A.PercentageID, 0)) + '% completed',
			'#000000' as StatusColor,
            T.DivID, 
            '' AS [Created By], 
            T.AssessmentID, 
            '', 
            '', 
            T.TaskDate,
            T.DateCompleted ,
            '', 
            '',
			CAST(0 as bit) as IsCompleted,
			'' as Location,
			  CAST(T.EntityContactID as varchar),
			  A.bittypeID,
			  null as LeadID,
			  null as StaffID,
			  '' AS ModuleDetails
      FROM Actions AS A 
      LEFT JOIN TaskReminder AS T 
            ON A.taskreminderid = T.TaskReminderID 
      LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) AS EC
            ON T.EntityContactID = EC.EntityContactID 
	  LEFT JOIN Entity e on e.EntityID = EC.EntityID
      LEFT JOIN Lookup AS L 
            ON A.bittypeID = L.LookupID
      LEFT JOIN (SELECT UserID, FirstName, Surname, StaffID FROM Users) AS U
            ON U.UserID = T.createbyID
      LEFT JOIN Staff S
            ON S.StaffID = U.StaffID 
            
      WHERE (@IsAdmin = 1 OR (T.DivID IN (SELECT DivisionID FROM UserDivisions WHERE CharIndex(',' + convert(varchar,UserID) +',' ,  ',' + @UserID + ',') > 0)
	  AND e.ReportCategoryID IN (SELECT ReportCategoryID FROM UserReportCategories WHERE UserID = @UserID))) AND
                  (@DivID IS NULL OR CharIndex(',' + convert(varchar,T.DivID) +',' ,  ',' + @DivID + ',') > 0) AND
                (@AddedByID IS NULL OR CharIndex(',' + convert(varchar,T.createbyID) +',' ,  ',' + @AddedByID + ',') > 0) AND
                  (@AssignedToID IS NULL OR CharIndex(',' + convert(varchar,A.AssignedTo) +',' ,  ',' + @AssignedToID + ',') > 0) AND
                  (A.comments LIKE '%' + @Description + '%' OR ISNULL(@Description,'') = '')AND
                  (ISNULL(@LeadDealName,'') = '') AND
                  (@JobDepartmentID IS NULL OR CharIndex(',' + convert(varchar,s.JobDepartment) +',' ,  ',' + @JobDepartmentID + ',') > 0) AND
                 ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(T.TaskDate as DATE) >= CAST(@DateFrom as DATE) AND CAST(T.TaskDate as DATE) <= CAST(@DateTo as DATE))) AND
                  ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(T.TaskDate as DATE) >= CAST(@StartDate as DATE) AND CAST(T.DateCompleted as DATE) <= CAST(@EndDate as DATE)))
				  AND (@KeyList IS NULL OR CharIndex(',' + convert(varchar,CONVERT(varchar, A.Actionid) + '##SubTask') +',' ,  ',' + @KeyList + ',') > 0)
	
	RETURN
END;
GO