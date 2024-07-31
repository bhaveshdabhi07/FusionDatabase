SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE   FUNCTION [dbo].[FnActivityReportAction]
(@UserID INT, @IsAdmin INT, @DivID nvarchar(max),
 @AddedByID nvarchar(max), 
 @AssignedToID nvarchar(max),
 @Description VARCHAR(100),
 @DateFrom DATETIME, 
 @DateTo DATETIME,
 @DateType VARCHAR(100),
 @LeadDealName VARCHAR(100) , 
 @JobDepartmentID nvarchar(max),
 @StartDate datetime,
 @EndDate datetime,
 @KeyList nvarchar(max))
RETURNS @ReturnTable TABLE (
	[key] varchar(max),
	[DivID] int null,
	[DateCreated] DateTime null,
	[Type] varchar(max) null,
	[SubType] varchar(max) null,
	[Description] varchar(max) null,
	[Subject] varchar(max) null,
	[Assignee] varchar(max) null,
	[Next Date] varchar(max) null,
	[Status] varchar(max) null,
	[StatusColor] varchar(max) null,
	[Created By] varchar(max) null,
	[EntityID] int null,
	[EntityContactID] int null,
	[EntityContactIDStr] varchar(max) null,
	[Perc] int null,
	[ID] int null,
	[StartDate] DateTime null,
	[EndDate] DateTime null,
	[AssignedTo] int null,
	[LeadName] varchar(max) null,
	[DealName] varchar(max) null,
	[CreatedBy] int null,
	[JobDepartment] int null,
	[IsCompleted] bit null,
	[Location] nvarchar(max),
	[EntityContactIDs] nvarchar(max),
	[SubTypeID] int null,
	[LeadID] int null,
	[StaffID] int null,
	[ModuleDetails] nvarchar(50)
)
AS
---------------------------------------------------------------------
--Modified By	:	Mubin Saiyed
--Modified Date	:	2024/07/26
-- Added Module and ID Details
BEGIN

DECLARE @UserLevelID int
set @UserLevelID = (select UserLevelID from Users where UserID = @UserID)

Declare @ReportCategories Table
(
  ReportCategory int
)

if(@UserID is not null and @IsAdmin != 1)
Begin
		Insert into @ReportCategories
		SELECT ReportCategoryID FROM UserReportCategories WHERE UserID = @UserID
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
            CONVERT(varchar, A.ActivityID) + '##Action' AS [key], 
            A.AddedByID AS CreatedBy, 
            A.EntityID, 
            A.EntityContactID, 
            ec.FirstName +' '+ec.Surname AS EntityContactIDStr, 
            'Action' AS Type, 
            L.Value AS SubType, 
            AA.AssigneeID AS AssignedTo,
            A.Comments AS Description, 
            '' AS Subject, 
            A.DateAdded AS DateCreated, 
            A.DateAction AS Date, 
            LO.Value AS Status, 
			ISNULL((select TOP 1 Color from ActionStatusMapping where UserID = @UserID AND StatusID = A.ActivityOutcomeID),
			ISNULL((select TOP 1 Color from ActionStatusMapping where RoleID = @UserLevelID AND StatusID = A.ActivityOutcomeID),'#000000')) as StatusColor,
            A.DivID, 
            U.FirstName + ' ' + U.Surname AS [Created By], 
            AU.FirstName + ' ' + AU.Surname AS [Assignee], 
            (CASE WHEN (select [Value] from Lookup where Class = 'ActOutcome' and LookupID = A.ActivityOutcomeID) like '%complete%' THEN '100' ELSE '0' END) AS Perc, 
            A.ActivityID AS ID, 
            A.DateAction AS StartDate, 
            A.DateNextAction AS EndDate,
            ISNULL(lead.LeadName,'') as LeadName,
            ISNULL(deal.LeadName,'') as DealName,
			ISNULL(A.isComplete,0) as IsCompleted,
			'' as Location,
			CAST(A.EntityContactID as varchar),
			A.ActivityTypeID,
			CASE WHEN A.LeadID IS NULL OR A.LeadID = 0 THEN A.DealID ELSE A.LeadID END as LeadID,
			NULL AS StaffID,
			Case
   				WHEN A.ProjectID is not null
					THEN 'Job:'+CONVERT(varchar(10),A.ProjectID)
				WHEN A.TicketID is not null
					THEN 'Ticket:'+CONVERT(varchar(10),A.TicketID)
				WHEN A.OpportunityID is not null
					THEN 'Opportunity:'+CONVERT(varchar(10),A.OpportunityID)
				WHEN tl.OriginDoc = 'StaffDisciplinary' and tl.OriginDocID is not null
					THEN 'StaffDisciplinary:'+CONVERT(varchar(10),tl.OriginDocID)
				WHEN tl.OriginDoc = 'Machine' and tl.OriginDocID is not null
					THEN 'Machine:'+CONVERT(varchar(10),tl.OriginDocID)
				WHEN tl.OriginDoc = 'StaffBooking' and tl.OriginDocID is not null
					THEN 'StaffBooking:'+CONVERT(varchar(10),tl.OriginDocID)
				WHEN A.LeadID is not null
					THEN 'Lead:'+CONVERT(varchar(10),A.LeadID)
				WHEN A.DealID is not null
					THEN 'Deal:'+CONVERT(varchar(10),A.DealID)
				ELSE ''
			END as ModuleDetails
      FROM Activity AS A 
      LEFT JOIN Lookup AS L 
            ON A.ActivityTypeID = L.LookupID 
      LEFT JOIN Lookup AS LO 
            ON A.ActivityOutcomeID = LO.LookupID 
	  LEFT JOIN ActivityAssignee AS AA 
            ON A.ActivityID = AA.ActivityID 
      LEFT JOIN (SELECT UserID, FirstName, Surname, StaffID FROM Users) AS U 
            ON U.UserID = A.AddedByID
	  LEFT JOIN (SELECT UserID, FirstName, Surname FROM Users) AS AU 
            ON AU.UserID = AA.AssigneeID
      LEFT JOIN Staff S
            ON S.StaffID = U.StaffID
	  LEFT JOIN Entity e
            ON A.EntityID = e.EntityID
	  LEFT JOIN EntityContact ec ON A.EntityContactID = ec.EntityContactID
      LEFt JOIn LeadDetails AS lead 
            on A.LeadId = lead.LeadID AND ISNULL(lead.isDeal,0) = 0
      LEFt JOIn LeadDetails AS deal 
            on A.DealID = deal.LeadID OR (A.LeadID = deal.LeadID AND deal.isDeal = 1)
      LEFt JOIn (select * from dbo.TimelineLink where NewDoc = 'Action') tl   
			on A.ActivityID = tl.NewDocID 
      WHERE (@IsAdmin = 1 OR (a.DivID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)
	AND ((select COUNT(*) from @ReportCategories) = 0 OR e.ReportCategoryID IN (select ReportCategory from @ReportCategories)))) AND
				  (@DivID Is NULL OR CHARINDEX(','+CONVERT(varchar,A.DivID)+',',','+@DivID+',')>0) AND
				  (@AddedByID Is NULL OR CHARINDEX(','+CONVERT(varchar,A.AddedByID)+',',','+@AddedByID+',')>0) AND

				  (@AssignedToID Is NULL OR A.ActivityID IN (select ActivityID from ActivityAssignee where CHARINDEX(','+CONVERT(varchar,AssigneeID)+',',','+@AssignedToID+',')>0)) AND
                  (A.Comments LIKE '%' + @Description + '%' OR ISNULL(@Description,'') = '') AND
                  ((Lead.LeadName LIKE '%' + @LeadDealName + '%' OR deal.leadname LIKE '%' + @LeadDealName + '%') OR ISNULL(@LeadDealName,'') = '') AND
				  (@JobDepartmentID Is NULL OR CHARINDEX(','+CONVERT(varchar,S.JobDepartment)+',',','+@JobDepartmentID+',')>0) AND
                  ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(A.DateAdded as DATE) >= CAST(@DateFrom as DATE) AND CAST(A.DateAdded as DATE) <= CAST(@DateTo as DATE))) AND
                  ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(A.DateAction as DATE) >= CAST(@StartDate as DATE) AND CAST(A.DateAction as DATE) <= CAST(@EndDate as DATE)))
				  AND (@KeyList IS NULL OR CharIndex(',' + convert(varchar,CONVERT(varchar, A.ActivityID) + '##Action') +',' ,  ',' + @KeyList + ',') > 0)
	RETURN
END;
GO