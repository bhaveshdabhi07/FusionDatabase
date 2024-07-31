SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[FnActivityReportNote](
@UserID nvarchar(max), @IsAdmin INT,
 @DivID nvarchar(max),
 @AddedByID nvarchar(max),
 @AssignedToID nvarchar(max), @Description VARCHAR(100), @DateFrom DATETIME, @DateTo DATETIME, @DateType VARCHAR(100), @LeadDealName VARCHAR(100) ,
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
	[Description] nvarchar(max)COLLATE Latin1_General_CI_AS null,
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
            CONVERT(varchar, N.NoteID) + '##Note', 
            N.createbyid, 
            N.EntityID, 
            ISNULL(N.EntityContactID, 0), 
            ec.FirstName +' '+ec.Surname, 
            'Note', 
            L.Lookup, 
            U.UserID, 
            N.Description,
            N.Subject,
            N.Date , 
            N.Date,
            (CASE WHEN N.isComplete = 1 THEN 'COMPLETED' ELSE 'OPEN' END), 
			(CASE WHEN N.isComplete = 1 THEN '#00FF00' ELSE '#FFA500' END),
            N.DivID, 
            U.FirstName + ' ' + U.Surname , 
            ISNULL(N.AssessmentID, 0) AS 'AssessmentID', 
            (CASE WHEN N.isComplete = 1 THEN '100' ELSE '0' END), 
            N.NoteID , 
            N.Date , 
            N.Date ,
            ISNULL(lead.LeadName,'') ,
            ISNULL(deal.LeadName,''),
			ISNULL(N.isComplete,0) as IsCompleted,
			'' as Location,
			CAST(ISNULL(N.EntityContactID, 0) as varchar),
			N.NoteTypeID,
			CASE WHEN N.LeadID IS NULL OR N.LeadID = 0 THEN N.DealID ELSE N.LeadID END as LeadID,
			N.StaffID,
			Case
				WHEN N.TicketID is not null
					THEN 'Ticket:'+CONVERT(varchar(10),N.TicketID)
				WHEN N.ActivityID is not null
					THEN 'Action:'+CONVERT(varchar(10),N.ActivityID)
				WHEN N.ProjectID is not null
					THEN 'Job:'+CONVERT(varchar(10),N.ProjectID)
				WHEN N.StaffDisciplinaryID is not null
					THEN 'StaffDisciplinary:'+CONVERT(varchar(10),N.StaffDisciplinaryID)
				WHEN tl.OriginDoc = 'Staff' and tl.OriginDocID is not null
					THEN 'Staff:'+CONVERT(varchar(10),tl.OriginDocID)
				WHEN tl.OriginDoc = 'Machine' and tl.OriginDocID is not null
					THEN 'Machine:'+CONVERT(varchar(10),tl.OriginDocID)
				WHEN N.QuoteID is not null
					THEN 'Quote:'+CONVERT(varchar(10),N.QuoteID)
				WHEN N.InvoiceID is not null
					THEN 'Debtor:'+CONVERT(varchar(10),N.InvoiceID)
				WHEN tl.OriginDoc = 'StaffBooking' and tl.OriginDocID is not null
					THEN 'StaffBooking:'+CONVERT(varchar(10),tl.OriginDocID)
				WHEN N.LeadID is not null
					THEN 'Lead:'+CONVERT(varchar(10),N.LeadID)
				WHEN N.DealID is not null
					THEN 'Deal:'+CONVERT(varchar(10),N.DealID)
				ELSE ''
			END as ModuleDetails
      FROM Notes AS N
      LEFT JOIN (SELECT UserID, FirstName, Surname, StaffID FROM Users) AS U
            ON U.UserID = N.createbyid
      LEFT JOIN Staff S 
            ON S.StaffID = U.StaffID
      LEFT JOIN (SELECT LookupID, Value AS Lookup FROM Lookup) AS L 
            ON L.LookupID = N.NoteTypeID
	  LEFT JOIN EntityContact ec ON N.EntityContactID = ec.EntityContactID
	  LEFT JOIN Entity e ON e.EntityID = N.EntityID
      LEFt JOIn LeadDetails AS lead 
            on N.LeadId = lead.LeadID AND ISNULL(lead.isDeal,0) = 0
      LEFt JOIn LeadDetails AS deal 
            on N.DealID = deal.LeadID OR (N.LeadID = deal.LeadID AND deal.isDeal = 1)
      LEFt JOIn (select * from dbo.TimelineLink where NewDoc = 'Note') tl   
			on N.NoteID = tl.NewDocID     
      WHERE (@IsAdmin = 1 OR (N.DivID IN (SELECT DivisionID FROM UserDivisions WHERE CharIndex(',' + convert(varchar,UserID) +',' ,  ',' + @UserID + ',') > 0)
	 AND ((select COUNT(*) from @ReportCategories) = 0 OR e.ReportCategoryID IN (select ReportCategory from @ReportCategories)))) AND

                  --(N.DivID = ISNULL(@DivID,0) OR ISNULL(@DivID,0) = 0) AND
				    (@DivID Is NULL OR CHARINDEX(','+CONVERT(varchar,N.DivID)+',',','+@DivID+',')>0) AND

                  --(N.CreatebyID = ISNULL(@AddedByID,0) OR ISNULL(@AddedByID,0) = 0) AND
				   (@AddedByID Is NULL OR CHARINDEX(','+CONVERT(varchar,N.CreatebyID)+',',','+@AddedByID+',')>0) AND

                 -- (U.USerID = ISNULL(@AssignedToID,0) OR ISNULL(@AssignedToID,0) = 0) AND
				  (@AssignedToID Is NULL OR CHARINDEX(','+CONVERT(varchar,U.USerID)+',',','+@AssignedToID+',')>0) AND

                  (N.Description LIKE '%' + @Description + '%' OR ISNULL(@Description,'') = '') AND
                  ((lead.LeadName LIKE '%' + @LeadDealName + '%' OR deal.leadName LIKE '%' + @LeadDealName + '%') OR ISNULL(@LeadDealName,'') = '')AND
                  --(S.JobDepartment = @JobDepartmentID OR ISNULL(@JobDepartmentID,0) = 0) AND
				   (@JobDepartmentID Is NULL OR CHARINDEX(','+CONVERT(varchar,S.JobDepartment)+',',','+@JobDepartmentID+',')>0) AND
                   ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(N.Date as DATE) >= CAST(@DateFrom as DATE) AND CAST(N.Date as DATE) <= CAST(@DateTo as DATE))) AND
                   ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(N.Date as DATE) >= CAST(@StartDate as DATE) AND CAST(N.Date as DATE) <= CAST(@EndDate as DATE)))
				   AND (@KeyList IS NULL OR CharIndex(',' + convert(varchar,CONVERT(varchar, N.NoteID) + '##Note') +',' ,  ',' + @KeyList + ',') > 0)
	RETURN
END;
GO