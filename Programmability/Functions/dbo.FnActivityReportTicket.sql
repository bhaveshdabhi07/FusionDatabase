SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[FnActivityReportTicket]
(@UserID nvarchar(max),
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
            CONVERT(varchar, T.ticketID) + '##Ticket', 
            T.LogByID, 
            T.EntityID, 
            TC.EntitycontactID, 
            ec.FirstName +' '+ec.Surname AS EntityContactIDStr, 
            'Ticket', 
            L.Value, 
            T.userID, 
            T.tMessage, 
            '',
            T.DateCaptured ,
            T.DateCaptured , 
            L_1.TicketStatus, 
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = T.tStatus),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLevelID AND StatusID = T.tStatus),'#000000')) as StatusColor,
            T.DivID, 
            U.FirstName + ' ' + U.Surname , 
            T.AssessmentID, 
            ISNULL(T.percentageComplete, 0) , 
            T.ticketID ,
            T.DateCaptured, 
            T.DateCaptured ,
            '', 
            '',
			ISNULL(T.isComplete,0) as IsCompleted,
			'' as Location,
			CAST(TC.EntitycontactID as varchar),
			T.TicketType,
			null as LeadID,
			NULL AS StaffID,
			'' AS ModuleDetails
      FROM Tickets AS T 
      LEFT JOIN (SELECT MAX(EntityContactID) AS EntitycontactID, TicketID FROM TicketContacts GROUP BY TicketID) AS TC 
            ON T.ticketID = TC.TicketID 
	  LEFT JOIN EntityContact ec ON TC.EntitycontactID = ec.EntityContactID
	  LEFT JOIN Entity e on e.EntityID = T.EntityID
      LEFT JOIN (SELECT UserID, FirstName, Surname, StaffID FROM Users) AS U
            ON U.UserID = T.LogByID 
      LEFT JOIN Staff S 
            ON S.StaffID = U.StaffID 
      LEFT JOIN (SELECT LookupID, Value AS TicketStatus FROM Lookup) AS L_1 
            ON L_1.LookupID = T.tStatus 
      LEFT JOIN Lookup AS L 
            ON L.LookupID = T.TicketType
            
      WHERE (@IsAdmin = 1 OR (T.DivID IN (SELECT DivisionID FROM UserDivisions WHERE CharIndex(',' + convert(varchar,UserID) +',' ,  ',' + @UserID + ',') > 0)
	  AND ((select COUNT(*) from @ReportCategories) = 0 OR e.ReportCategoryID IN (select ReportCategory from @ReportCategories)))) AND
                  (@DivID IS NULL OR CharIndex(',' + convert(varchar,T.DivID) +',' ,  ',' + @DivID + ',') > 0) AND
                  (@AddedByID IS NULL OR CharIndex(',' + convert(varchar,T.LogByID) +',' ,  ',' + @AddedByID + ',') > 0) AND
                  (@AssignedToID IS NULL OR CharIndex(',' + convert(varchar,T.userID) +',' ,  ',' + @AssignedToID + ',') > 0) AND
                  (T.tMessage LIKE '%' + @Description + '%' OR ISNULL(@Description,'') = '')AND
                  (ISNULL(@LeadDealName,'') = '') AND
                  (@JobDepartmentID IS NULL OR CharIndex(',' + convert(varchar,s.JobDepartment) +',' ,  ',' + @JobDepartmentID + ',') > 0) AND
                  ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(T.DateCaptured as DATE) >= CAST(@DateFrom as DATE) AND CAST(T.DateCaptured as DATE) <= CAST(@DateTo as DATE))) AND
                  ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(T.DateCaptured as DATE) >= CAST(@StartDate as DATE) AND CAST(T.DateCaptured as DATE) <= CAST(@EndDate as DATE)))
                 AND (@KeyList IS NULL OR CharIndex(',' + convert(varchar,CONVERT(varchar, T.ticketID) + '##Ticket') +',' ,  ',' + @KeyList + ',') > 0)
	
	RETURN
END;
GO