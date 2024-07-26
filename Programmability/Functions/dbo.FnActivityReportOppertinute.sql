SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[FnActivityReportOppertinute]
(@UserID NVARCHAR(MAX), 
@IsAdmin INT, 
@DivID NVARCHAR(MAX),
@AddedByID NVARCHAR(MAX),
@AssignedToID NVARCHAR(MAX), 
@Description VARCHAR(100), 
@DateFrom DATETIME, 
@DateTo DATETIME, 
@DateType VARCHAR(100), 
@LeadDealName VARCHAR(100) , 
@JobDepartmentID NVARCHAR(MAX),
@StartDate Datetime ,
@EndDate Datetime,
@KeyList nvarchar(max))
RETURNS @ReturnTable TABLE (
	[key] varchar(max)COLLATE Latin1_General_CI_AS ,
	[DivID] int null,
	[DateCreated] DateTime null,
	[Type] varchar(max)COLLATE Latin1_General_CI_AS  null,
	[SubType] varchar(max)COLLATE Latin1_General_CI_AS  null,
	[Description] varchar(max)COLLATE Latin1_General_CI_AS  null,
	[Subject] varchar(max)COLLATE Latin1_General_CI_AS  null,
	[Assignee] varchar(max)COLLATE Latin1_General_CI_AS  null,
	[Next Date] DateTime null,
	[Status] varchar(max)COLLATE Latin1_General_CI_AS  null,
	[StatusColor] varchar(max)COLLATE Latin1_General_CI_AS  null,
	[Created By] varchar(max)COLLATE Latin1_General_CI_AS  null,
	[EntityID] int null,
	[EntityContactID] int null,
	[EntityContactIDStr] varchar(max)COLLATE Latin1_General_CI_AS  null,
	[Perc] int null,
	[ID] int null,
	[StartDate] DateTime null,
	[EndDate] DateTime null,
	[AssignedTo] int null,
	[LeadName] varchar(max)COLLATE Latin1_General_CI_AS  null,
	[DealName] varchar(max)COLLATE Latin1_General_CI_AS  null,
	[CreatedBy] int null,
	[JobDepartment] int null,
	[IsCompleted] bit null,
	[Location] nvarchar(max)COLLATE Latin1_General_CI_AS ,
	[EntityContactIDs] varchar(max)COLLATE Latin1_General_CI_AS  null,
	[SubTypeID] int null,
	[LeadID] int null,
	[StaffID] int null,
	[ModuleDetails] nvarchar(50)
)
AS
BEGIN

DECLARE @UserLevelID int
set @UserLevelID = (select UserLevelID from Users where UserID = @UserID)

	insert into @ReturnTable 
	(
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
		[JobDepartment],
		[IsCompleted],
		[Location],
		[EntityContactIDs],
		[SubTypeID],
		[LeadID],
		[StaffID],
		[ModuleDetails]
	)
	 SELECT 
            CONVERT(varchar, N.OpportunityID) + '##Oppertinute' as [key], 
			N.CreatedBy as [CreatedBy],
			N.EntityID as [EntityID],
			ISNULL(oppc.ContactID, 0) as [EntityContactID] ,
			ec.FirstName +' '+ec.Surname AS EntityContactIDStr,
			'Oppertinute' as [Type],
			'' as [SubType],
			U.UserID as [AssignedTo],
			N.Notes as [Description],
			N.Product as [Subject],
			N.CreatedDate as [DateCreated],
			N.CreatedDate as [NextDate],
			LS.Value as [Status],
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = N.StatusID),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLevelID AND StatusID = N.StatusID),'#000000')) as StatusColor,
			'' as [DivID],
			U.FirstName + ' ' + U.Surname as [Created By],
			U.FirstName + ' ' + U.Surname as [Assignee],
			'' AS Perc, 
			N.OpportunityID  AS [ID],
			N.CreatedDate as [StartDate],
			N.CreatedDate as [EndDate],
            '' as [LeadName],
			'' as [DealName],
			'' as [JobDepartment],
			CAST(0 as bit) as [IsCompleted],
             '' as Location,
			 CAST(ISNULL(oppc.ContactID, 0) as varchar) as [EntityContactIDs],
			 null as SubTypeID,
			 null as LeadID,
			 null as StaffID,
			 '' as ModuleDetails
      FROM Opportunities AS N
      LEFT JOIN OpportunitiesContacts as oppc 
            on oppc.OpportunityID = N.OpportunityID
	  LEFT JOIN EntityContact ec ON oppc.ContactID = ec.EntityContactID
      LEFT JOIN (SELECT UserID, FirstName, Surname, StaffID FROM Users) U
            ON U.UserID = N.SalesConsID
      LEFT JOIN Staff S
            ON S.StaffID = U.StaffID 
	  LEFT JOIN Lookup AS LS 
            ON N.StatusID = LS.LookupID
      WHERE (N.DivisionID IN (SELECT DivisionID FROM UserDivisions WHERE CharIndex(',' + convert(varchar,UserID) +',' ,  ',' + @UserID + ',') > 0) OR @IsAdmin = 1) AND
	   (@DivID IS NULL OR CharIndex(',' + convert(varchar,N.DivisionID) +',' ,  ',' + @DivID + ',') > 0) AND
	   (@AddedByID IS NULL OR CharIndex(',' + convert(varchar,N.CreatedBy) +',' ,  ',' + @AddedByID + ',') > 0) AND
	   --(@AssignedToID IS NULL OR CharIndex(',' + convert(varchar,U.UserID) +',' ,  ',' + @AssignedToID + ',') > 0) AND
       (N.Notes LIKE '%' + @Description + '%' OR ISNULL(@Description,'') = '')AND
       (ISNULL(@LeadDealName,'') = '') AND
       (@JobDepartmentID IS NULL OR CharIndex(',' + convert(varchar,s.JobDepartment) +',' ,  ',' + @JobDepartmentID + ',') > 0) AND
       ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(N.CreatedDate as DATE) >= CAST(@DateFrom as DATE) AND CAST(N.CreatedDate as DATE) <= CAST(@DateTo as DATE))) AND
       ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(N.SaleDate as DATE) >= CAST(@StartDate as DATE) AND CAST(N.SaleDate as DATE) <= CAST(@EndDate as DATE)))
	   AND (@KeyList IS NULL OR CharIndex(',' + convert(varchar,CONVERT(varchar, N.OpportunityID) + '##Oppertinute') +',' ,  ',' + @KeyList + ',') > 0)
	RETURN
END;
GO