SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[FnActivityReportCallLog]
(
	@UserID nvarchar(max), 
	@IsAdmin INT, 
	@DivID nvarchar(max), 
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
	@KeyList nvarchar(max)
)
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
	[ModuleDetails] [nvarchar](50) NULL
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
            CONVERT(varchar, CL.CallLogID) + '##' + CASE isnull(AdvCall, 0) WHEN 0 THEN 'Call' ELSE 'AdvancedCall' END, 
            CL.CallCreatorID, 
            EC.EntityID, 
            CL.EntityContactID, 
            ec.ContactName AS EntityContactIDStr, 
            CASE isnull(AdvCall, 0) WHEN 0 THEN 'Call' ELSE 'Advanced Call' END, 
            L.Value, 
            CL.UserID, 
            CL.CallDescription, 
            CL.CallSubject, 
            CL.CallDate, 
            CL.ReminderDate,
            (CASE WHEN CL.isComplete = 1 THEN 'COMPLETED' ELSE 'OPEN' END), 
			(CASE WHEN CL.isComplete = 1 THEN '#00FF00' ELSE '#FFA500' END),
            CL.DivID,
            U.FirstName + ' ' + U.Surname, 
            CL.AssessmentID, 
            (CASE WHEN CL.isComplete = 1 THEN '100' ELSE '0' END), 
            CL.CallLogID, 
            CL.Date, 
            CL.Enddate,
            ISNULL(lead.LeadName,''),
            ISNULL(deal.LeadName,''),
			ISNULL(CL.isComplete,0) as IsCompleted,
			'' as Location,
			CAST(CL.EntityContactID as varchar),
			CL.CallTypeID,
			CASE WHEN CL.LeadID IS NULL OR CL.LeadID = 0 THEN CL.DealID ELSE CL.LeadID END as LeadID,
			CL.StaffID,
			Case
   				WHEN CL.ProjectID is not null
					THEN 'Job:'+CONVERT(varchar(10),CL.ProjectID)
				WHEN tl.OriginDoc = 'Ticket' and tl.OriginDocID is not null
					THEN 'Ticket:'+CONVERT(varchar(10),tl.OriginDocID)
				WHEN CL.OpportunityId is not null
					THEN 'Opportunity:'+CONVERT(varchar(10),CL.OpportunityId)
				WHEN tl.OriginDoc = 'StaffDisciplinary' and tl.OriginDocID is not null
					THEN 'StaffDisciplinary:'+CONVERT(varchar(10),tl.OriginDocID)
				WHEN tl.OriginDoc = 'Staff' and tl.OriginDocID is not null
					THEN 'Staff:'+CONVERT(varchar(10),tl.OriginDocID)
				WHEN tl.OriginDoc = 'Machine' and tl.OriginDocID is not null
					THEN 'Machine:'+CONVERT(varchar(10),tl.OriginDocID)
				WHEN tl.OriginDoc = 'StaffBooking' and tl.OriginDocID is not null
					THEN 'StaffBooking:'+CONVERT(varchar(10),tl.OriginDocID)
				WHEN CL.LeadID is not null
					THEN 'Lead:'+CONVERT(varchar(10),CL.LeadID)
				WHEN CL.DealID is not null
					THEN 'Deal:'+CONVERT(varchar(10),CL.DealID)
				ELSE ''
			END as ModuleDetails
      FROM CallLog AS CL
      LEFT JOIN (SELECT EntityContactID, EntityID,FirstName +' '+Surname as ContactName FROM EntityContact) AS EC 
            ON CL.EntityContactID = EC.EntityContactID
	  LEFT JOIN Entity e
            ON e.EntityID = EC.EntityID
      LEFT JOIN Lookup AS L 
            ON CL.CallTypeID = L.LookupID
      LEFT JOIN Lookup AS LO 
            ON CL.BusResID = LO.LookupID
      LEFT JOIN (SELECT UserID, FirstName, Surname,  StaffID FROM Users) AS U 
            ON U.UserID = CL.CallCreatorID
      LEFT JOIN Staff S
            ON S.StaffID = U.StaffID
      LEFt JOIn LeadDetails AS lead 
            on CL.LeadId = lead.LeadID AND ISNULL(lead.isDeal,0) = 0
      LEFt JOIn LeadDetails AS deal 
            on CL.DealID = deal.LeadID OR (CL.LeadID = deal.LeadID AND deal.isDeal = 1)
		LEFT JOIN Staff S1
            ON S1.StaffID = CL.StaffID
      LEFt JOIn (select * from TimelineLink where NewDoc = 'Calllog') tl   
		on CL.CallLogID = tl.NewDocID        
      WHERE (@IsAdmin = 1 OR (CL.DivID IN (SELECT DivisionID FROM UserDivisions WHERE CharIndex(',' + convert(varchar,UserID) +',' ,  ',' + @UserID + ',') > 0)
	  AND ((select COUNT(*) from @ReportCategories) = 0 OR e.ReportCategoryID IN (select ReportCategory from @ReportCategories)))) AND
				 (@DivID Is NULL OR CHARINDEX(','+CONVERT(varchar,CL.DivID)+',',','+@DivID+',')>0) AND
				  (@AddedByID Is NULL OR CHARINDEX(','+CONVERT(varchar,CL.CallCreatorID)+',',','+@AddedByID+',')>0) AND
				   (@AssignedToID Is NULL OR CHARINDEX(','+CONVERT(varchar,CL.UserID)+',',','+@AssignedToID+',')>0) AND

                  (CL.CallDescription LIKE '%' + @Description + '%' OR ISNULL(@Description,'') = '') AND
                  ((Lead.LeadName LIKE '%' + @LeadDealName + '%' OR Deal.leadname LIKE '%' + @LeadDealName + '%') OR ISNULL(@LeadDealName,'') = '')AND
				   (@JobDepartmentID Is NULL OR CHARINDEX(','+CONVERT(varchar,S.JobDepartment)+',',','+@JobDepartmentID+',')>0) AND
                   ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(CL.CallDate as DATE) >= CAST(@DateFrom as DATE) AND CAST(CL.CallDate as DATE) <= CAST(@DateTo as DATE))) AND
                   ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(CL.Date as DATE) >= CAST(@StartDate as DATE) AND CAST(CL.Enddate as DATE) <= CAST(@EndDate as DATE)))
				   AND (@KeyList IS NULL OR CharIndex(',' + convert(varchar,CONVERT(varchar, CL.CallLogID) + '##' + CASE isnull(AdvCall, 0) WHEN 0 THEN 'Call' ELSE 'AdvancedCall' END) +',' ,  ',' + @KeyList + ',') > 0)
	
	RETURN
END;
GO