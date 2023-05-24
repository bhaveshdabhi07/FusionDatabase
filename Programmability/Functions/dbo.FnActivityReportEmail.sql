SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE     FUNCTION [dbo].[FnActivityReportEmail]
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
	[key] varchar(max),
	[DivID] int null,
	[DateCreated] DateTime null,
	[Type] varchar(max) null,
	[SubType] varchar(max) null,
	[Description] varchar(max) null,
	[Subject] varchar(max) null,
	[Assignee] varchar(max) null,
	[Next Date] DateTime null,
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
	[EntityContactIDs] varchar(max) null,
	[SubTypeID] int null,
	[LeadID] int null
)
AS
BEGIN

DECLARE @UserLevelID int
set @UserLevelID = (select UserLevelID from Users where UserID = @UserID)

Insert into @ReturnTable 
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
		[LeadID]
	)
select MessagingID,
		CreatedByUserID, 
		null, 
		null, 
		null, 
		'Email', 
		FromDocType, 
		null, 
		null, 
		MessageSubject, 
		DateCreated,
		null,
		null, 
		null,
		null, 
		isnull(ur.FirstName,'')+' '+isnull(ur.Surname,''),
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null from Messaging mg
		left join Users ur on mg.CreatedByUserID=ur.UserID
		 WHERE (@DivID IS NULL OR 1=0) AND
	   (@AddedByID IS NULL OR CharIndex(',' + convert(varchar,CreatedByUserID) +',' ,  ',' + @AddedByID + ',') > 0) AND
	   --(@AssignedToID IS NULL OR CharIndex(',' + convert(varchar,U.UserID) +',' ,  ',' + @AssignedToID + ',') > 0) AND
       (1=0 OR ISNULL(@Description,'') = '')AND
       (ISNULL(@LeadDealName,'') = '') AND
       (@JobDepartmentID IS NULL OR 1=0) AND
       ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(DateCreated as DATE) >= CAST(@DateFrom as DATE) AND CAST(DateCreated as DATE) <= CAST(@DateTo as DATE))) AND
       ((@StartDate IS NULL AND @EndDate IS NULL) OR 1=0)
	   AND (@KeyList IS NULL OR 1=0)
	   AND mg.SendEmail=1
RETURN
END;
GO