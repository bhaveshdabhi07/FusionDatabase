SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[FnActivityReportJob]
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

Declare @JobIDs Table
(
  JobID int
)

if(@AssignedToID is not null)
Begin
		Insert into @JobIDs
		SELECT jt.ProjectID FROM JobTechnician jt join Users u on jt.StaffID = u.StaffID
		WHERE CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @AssignedToID + ',') > 0
End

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
            CONVERT(varchar, P.ProjectID) + '##Job', 
            P.CreatedBy, 
            P.EntityID, 
            (select TOP 1 EntityContactID from ProjContacts where ProjectID = P.ProjectID), 
			STUFF((SELECT DISTINCT ',' + enc.FirstName + ' ' + enc.Surname
                        FROM ProjContacts md
                        left join EntityContact enc on enc.EntityContactID = md.EntityContactID
                        WHERE md.ProjectID = P.ProjectID
                        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, ''),
            'Job', 
            ISNULL(L.Value, ''), 
            (select TOP 1 u.UserID from JobTechnician jt join Users u on jt.StaffID = u.StaffID where jt.ProjectID = P.ProjectID), 
            P.ProjectName, 
            P.ProjectNotes,
            P.DateAdded , 
            P.DateAdded , 
            LS.Value, 
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = P.ProjectStateID),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLevelID AND StatusID = P.ProjectStateID),'#000000')) as StatusColor,
            P.DivID, 
            CU.FirstName +' '+CU.Surname, 
            P.AssessmentID, 
            '0' AS Perc, 
            P.ProjectID , 
            P.DateStart, 
            P.DateEnd,
            '', 
            '',
			Isnull(P.IsComplete,0) as IsCompleted,
			P.Location,
			STUFF((SELECT DISTINCT ',' + CAST(md.EntityContactID as varchar)
                        FROM ProjContacts md
                        WHERE md.ProjectID = P.ProjectID
                        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, ''),
						P.ProjectTypeID,
			null as LeadID,
			NULL AS StaffID,
			'' AS ModuleDetails
      FROM Projects AS P
      LEFT JOIN Lookup AS L 
            ON P.ProjectTypeID = L.LookupID
	  LEFT JOIN (SELECT FirstName, Surname,UserID FROM Users) AS CU
            ON P.CreatedBy = CU.UserID
      LEFT JOIN Lookup AS LS 
            ON P.ProjectStateID = LS.LookupID
      LEFT JOIN (SELECT UserID, DefaultdivisionID FROM Users) AS UD 
            ON P.ProjectManagerID = UD.UserID
	  LEFT JOIN EntityContact ec ON p.EntityContactID = ec.EntityContactID
	  LEFT JOIN Entity e ON e.EntityID = P.EntityID
      WHERE (ISNULL(P.isJob, 0) = 1)AND 
      (@IsAdmin = 1 OR (P.DivID IN (SELECT DivisionID FROM UserDivisions WHERE CharIndex(',' + convert(varchar,UserID) +',' ,  ',' + @UserID + ',') > 0)
	  AND ((select COUNT(*) from @ReportCategories) = 0 OR e.ReportCategoryID IN (select ReportCategory from @ReportCategories)))) AND
	  (@DivID Is NULL OR CHARINDEX(','+CONVERT(varchar,P.DivID)+',',','+@DivID+',')>0) AND
      (@AddedByID Is NULL OR CHARINDEX(','+CONVERT(varchar,P.CreatedBy)+',',','+@AddedByID+',')>0) AND
      (@AssignedToID Is NULL OR P.ProjectID IN (select JobID from @JobIDs)) AND
      (ISNULL(@Description,'') = '' OR P.ProjectName LIKE '%' + @Description + '%')AND
      (ISNULL(@LeadDealName,'') = '') AND
       (@JobDepartmentID Is NULL OR CHARINDEX(','+CONVERT(varchar,P.JobDepartmentID)+',',','+@JobDepartmentID+',')>0) AND
      ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(P.DateAdded as DATE) >= CAST(@DateFrom as DATE) AND CAST(P.DateAdded as DATE) <= CAST(@DateTo as DATE))) AND
      ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(P.DateStart as DATE) >= CAST(@StartDate as DATE) AND CAST(P.DateEnd as DATE) <= CAST(@EndDate as DATE)))
	   AND (@KeyList IS NULL OR CharIndex(',' + convert(varchar,CONVERT(varchar, P.ProjectID) + '##Job') +',' ,  ',' + @KeyList + ',') > 0)
	RETURN
END;
GO