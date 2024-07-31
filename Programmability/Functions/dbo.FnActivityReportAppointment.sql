SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[FnActivityReportAppointment](
@UserID nvarchar(max),
 @IsAdmin INT, 
 @DivID nvarchar(max),
 @AddedByID nvarchar(max),
 @AssignedToID nvarchar(max),
  @Description VARCHAR(100), @DateFrom DATETIME, @DateTo DATETIME, @DateType VARCHAR(100), @LeadDealName VARCHAR(100) , 
 @JobDepartmentID nvarchar(max),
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
	[ModuleDetails] [nvarchar](50) NULL
)
AS
---------------------------------------------------------------------
--Modified By	:	Bhavesh Dabhi
--Modified Date	:	2020/10/29
-- resolved report category filter issue for the normal user.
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
            CONVERT(varchar, A.AppointmentID) + '##Appointment', 
            A.CreateUserID, 
            ISNULL(A.EntityID, 0), 
            null AS EntityContactID, 
            STUFF((SELECT DISTINCT ',' + enc.FirstName + ' ' + enc.Surname
                        FROM AppointmentContacts md
                        left join EntityContact enc on enc.EntityContactID = md.EntityContactID
                        WHERE md.apptID = A.AppointmentID
                        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '') ,
            'Appointment',
        CONVERT(nvarchar, L.Value), 
        CONVERT(nvarchar, A.ForUserID), 
        A.Notes, 
        A.Subject, 
        A.CreatedDate as DateCreated, 
        A.Date,
        (CASE WHEN A.Cancelled = 1 THEN 'CANCELLED'
                  WHEN A.NotHeld = 1 THEN 'NOTHELD'
				   WHEN A.isConfirmed = 1 THEN 'CONFIRMED'
                  WHEN A.Held = 1 OR [EndDate] < getdate() THEN 'COMPLETED'
                  ELSE 'OPEN' END) AS Expr3, 
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND ClassType = 'AppointmentMeetingType' AND
			StatusID = (CASE WHEN A.Cancelled = 1 THEN 4
                  WHEN A.NotHeld = 1 THEN 3
				   WHEN A.isConfirmed = 1 THEN 6
                  WHEN [EndDate] < getdate() THEN 2
                  ELSE 1 END)),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLevelID AND ClassType = 'AppointmentMeetingType' AND 
			StatusID = (CASE WHEN A.Cancelled = 1 THEN 4
                  WHEN A.NotHeld = 1 THEN 3
				   WHEN A.isConfirmed = 1 THEN 6
                  WHEN [EndDate] < getdate() THEN 2
                  ELSE 1 END)),'#000000')) as StatusColor,
            CONVERT(nvarchar, U.DefaultdivisionID) AS Expr6,
        UN.FirstName + ' ' + UN.Surname AS [Created By], 
        U.FirstName +' '+U.Surname AS Expr7, 
        (CASE WHEN (A.NotHeld is null OR A.NotHeld = 0) AND ([EndDate] < getdate() OR A.Cancelled = 1) THEN '100' ELSE '0' END) AS Perc, 
        A.AppointmentID AS ID, 
        A.Date AS StartDate, 
        A.EndDate,
        ISNULL(lead.LeadName,'') as LeadName,
        ISNULL(deal.LeadName,'') as DealName,
		ISNULL(A.Held,0) as IsCompleted,
		A.Location,
		STUFF((SELECT DISTINCT ',' + CAST(md.EntityContactID as varchar)
                        FROM AppointmentContacts md
                        WHERE md.apptID = A.AppointmentID
                        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '') as EntityContactIDs,
						A.AppointmentType,
		CASE WHEN A.LeadID IS NULL OR A.LeadID = 0 THEN A.DealID ELSE A.LeadID END as LeadID,
		NULL as StaffID,
		Case
			WHEN A.OpportunityId is not null
				THEN 'Opportunity:'+CONVERT(varchar(10),a.OpportunityId)
			WHEN tl.OriginDoc = 'Ticket' and tl.OriginDocID is not null
				THEN 'Ticket:'+CONVERT(varchar(10),tl.OriginDocID)
			WHEN A.ActivityID is not null
				THEN 'Action:'+CONVERT(varchar(10),A.ActivityID)
			WHEN tl.OriginDoc = 'StaffDisciplinary' and tl.OriginDocID is not null
				THEN 'StaffDisciplinary:'+CONVERT(varchar(10),tl.OriginDocID)
			WHEN tl.OriginDoc = 'Machine' and tl.OriginDocID is not null
				THEN 'Machine:'+CONVERT(varchar(10),tl.OriginDocID)
			WHEN A.StaffCalendarID is not null
				THEN 'Staff Booking:'+CONVERT(varchar(10),A.StaffCalendarID)
			WHEN  A.LeadID is not null
				THEN 'Lead:'+CONVERT(varchar(10),A.LeadID)
			WHEN A.DealID is not null
				THEN 'Deal:'+CONVERT(varchar(10),A.DealID)
			ELSE ''
		END as ModuleDetails
      FROM Appointment AS A
      LEFT JOIN Lookup AS L 
            ON A.AppointmentType = L.LookupID
      LEFT JOIN (SELECT UserID, FirstName, Surname, DefaultdivisionID, StaffID FROM Users) U 
            ON A.ForUserID = U.UserID
      LEFT JOIN (SELECT UserID, FirstName, Surname , StaffID FROM Users) AS UN 
            ON UN.UserID = A.CreateUserID
      LEFT JOIN Staff S 
            ON S.StaffID = UN.StaffID 
	  LEFT JOIN Entity e 
            ON e.EntityID = A.EntityID 
      LEFt JOIn LeadDetails AS lead 
            on A.LeadId = lead.LeadID AND ISNULL(lead.isDeal,0) = 0
      LEFt JOIn LeadDetails AS deal 
            on A.DealID = deal.LeadID OR (A.LeadID = deal.LeadID AND deal.isDeal = 1)
      LEFt JOIn (select * from dbo.TimelineLink where NewDoc = 'Appointment') tl   
			on A.AppointmentID = tl.NewDocID     
      WHERE (@IsAdmin = 1 OR (U.DefaultdivisionID IN (SELECT DivisionID FROM UserDivisions WHERE CharIndex(',' + convert(varchar,UserID) +',' ,  ',' + @UserID + ',') > 0)
	  AND ((select COUNT(*) from @ReportCategories) = 0 OR e.ReportCategoryID IN (select ReportCategory from @ReportCategories)))) AND
				   (@DivID Is NULL OR CHARINDEX(','+CONVERT(varchar,U.DefaultdivisionID)+',',','+@DivID+',')>0) AND
				    (@AddedByID Is NULL OR CHARINDEX(','+CONVERT(varchar,A.CreateUserID)+',',','+@AddedByID+',')>0) AND
				   (@AssignedToID Is NULL OR CHARINDEX(','+CONVERT(varchar,A.ForUserID)+',',','+@AssignedToID+',')>0) AND
                   (A.Notes LIKE '%' + @Description + '%' OR ISNULL(@Description,'') = '') AND
                   ((lead.LeadName LIKE '%' + @LeadDealName + '%' OR deal.leadName LIKE '%' + @LeadDealName + '%') OR ISNULL(@LeadDealName,'') = '')AND
				   (@JobDepartmentID Is NULL OR CHARINDEX(','+CONVERT(varchar,S.JobDepartment)+',',','+@JobDepartmentID+',')>0) AND
                   ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(A.Date as DATE) >= CAST(@DateFrom as DATE) AND CAST(A.Date as DATE) <= CAST(@DateTo as DATE))) AND
                   ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(A.ActualStartDate as DATE) >= CAST(@StartDate as DATE) AND CAST(A.ActualEndDate as DATE) <= CAST(@EndDate as DATE))) 
				   AND (@KeyList IS NULL OR CharIndex(',' + convert(varchar,CONVERT(varchar, A.AppointmentID) + '##Appointment') +',' ,  ',' + @KeyList + ',') > 0)
	RETURN
END;
GO