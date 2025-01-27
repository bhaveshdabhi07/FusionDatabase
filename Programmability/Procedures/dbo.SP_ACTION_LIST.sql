SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_ACTION_LIST](
@Start BIGINT = null,
@Length BIGINT = null,
@SortColumn AS INT = null,
@SortDir AS NVARCHAR(10) = null,
@RoleID AS INT,
@UserID AS INT,
@IsAdmin AS bit,
@DivisionID AS int,
@CompaniesContact as Nvarchar(max),
@Contact AS int,
@AssignToList as Nvarchar(max),
@AddedByList as Nvarchar(max),
@OutComeList as Nvarchar(max),
@ActionSectionList as Nvarchar(max),
@TypeList as Nvarchar(max),
@Comments as Nvarchar(max),
@DateFrom as datetime,
@DateTo as datetime,
@DateAddedFrom as datetime,
@DateAddedTo as datetime,
@LeadDealName as Nvarchar(max),
@CompanyName as Nvarchar(max),
@ShowCompleted as BIT = 0,
@ActionIDs  as varchar(max) = null,
@IsExport as bit,
@Departments as Nvarchar(max),
@Subject as Nvarchar(max) = null
)
AS 
--Created by : BHAVESH DABHI
--Created date : 2021/02/02
--Modified by : BHAVESH DABHI
--Last modified : 2025/01/24
--Comments    : Added condition for to do list
BEGIN
DECLARE @UserModuleID int
SET @UserModuleID = (select TOP 1 UserModuleId from UserModule where ModuleName = 'Action')

if @Length = -1 Set @Length = 2147483647

if @Start IS NULL Set @Start = 0

if @Length IS NULL Set @Length = 2147483647 - @Start

if @SortDir IS NULL Set @SortDir = 'desc'

if @SortColumn IS NULL Set @SortColumn = 0

Declare @ActionGroupIDs Table
(
  ActionGroupID int
)

IF(@IsAdmin = 0)
BEGIN
	 Insert into @ActionGroupIDs
     select DISTINCT agm.ActionGroupId from ActionGroupMapping agm 
	 where agm.UserID = @UserID AND ISNULL(agm.isHidden,0) = 0
END

select outtbl.* into #tmptbl
from (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.ActionId END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.ActionId END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.ActionId END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.ActionId END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.Company END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.Company END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.Contact END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.Contact END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.AddedBy END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.AddedBy END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.AssignedTo END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.AssignedTo END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.ActionType END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.ActionType END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.Outcome END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.Outcome END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.ReminderDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.ReminderDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.DateAdded END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.DateAdded END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.Comments END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.Comments END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.LeadName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.LeadName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.DealName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.DealName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.ActionId END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.ActionId END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.ActionSection END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.ActionSection END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.LastModifiedDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.LastModifiedDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.ModifiedUser END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.ModifiedUser END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 17 THEN B.PriorityName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 17 THEN B.PriorityName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 23 THEN B.Department END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 23 THEN B.Department END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 25 THEN B.Subject END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 25 THEN B.Subject END desc
--DateCreated
) AS [Key], *
FROM
(SELECT
A.ActivityID as ActionId,
A.ReminderDate,
A.DateAdded,
A.EntityID,
A.DivisionID as DivID,
A.EntityContactID as EntityContactId,
A.ActivityTypeID as ActivityTypeId,
A.ActivityOutcomeID,
A.AddedByID,
A.Type,
A.ActivityType as ActionType,
ISNULL((select TOP 1 Color from ActionStatusMapping where UserID = @UserID AND StatusID = A.ActivityTypeID AND ActionGroupID=A.ActionSectionID AND ClassType = 'activity type'),
			ISNULL((select TOP 1 Color from ActionStatusMapping where RoleID = @RoleID AND StatusID = A.ActivityTypeID AND ActionGroupID=A.ActionSectionID AND ClassType = 'activity type'),'#000000')) as ActivityTypeColor,
A.Company,
A.Contact,
A.ActivityOutcome as Outcome,
A.Comments,
A.Subject,
A.AssignedTo,
A.AddedBy,
A.AddedByPicture,
CONVERT(bit, 'false') AS isExpired,
(CASE WHEN (select TOP 1 JobChecklistID from JobChecklist where ActivityID = A.ActivityID) IS NOT NULL THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as isChecklistCaptured,
(CASE WHEN (select TOP 1 ActionTaskID from ActionTask where ActivityID = A.ActivityID) IS NOT NULL THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as isTaskCaptured,
A.LeadName,
A.DealName,
A.CompanyEmail,
A.ActionSection,
ISNULL((select TOP 1 Color from ActionStatusMapping where UserID = @UserID AND StatusID = A.ActivityOutcomeID AND ActionGroupID=A.ActionSectionID AND ClassType = 'actoutcome'),
			ISNULL((select TOP 1 Color from ActionStatusMapping where RoleID = @RoleID AND StatusID = A.ActivityOutcomeID AND ActionGroupID=A.ActionSectionID AND ClassType = 'actoutcome'),'#000000')) as StatusColor,
A.ActionSectionID,
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = A.ActionSectionID AND isListStatus=1 AND ClassType = 'actiongroup'),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = A.ActionSectionID AND isListStatus=1 AND ClassType = 'actiongroup'),'#000000')) as ActionSectionColor,
A.LastModifiedDate,
A.ModifiedUser,
A.ModifiedByPicture,
A.AssignedToImages,
A.AssignToIDs,
A.PriorityID,
A.PriorityName,
dbo.ActionHasActivity(A.ActivityID,@UserId,@IsAdmin) as ActionHasActivity,
DateDiff(day,A.DateAdded,A.ReminderDate) as [ProgressLevel],
CASE WHEN A.IsComplete = 1 THEN DateDiff(day,A.DateAdded,A.ReminderDate) ELSE DateDiff(day,GetDate(),A.ReminderDate) END as [CurrentProgress],
A.Department,
(CASE WHEN (select COUNT(*) from ToDoList where ISNULL(isComplete,0) != 1 AND ISNULL(IsRemoved,0) != 1 AND UserModuleID = @UserModuleID AND UserID = @UserID AND RecordID =A.ActivityID) > 0 THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsToDoAdded
FROM V_ACTION_LIST AS A
WHERE 
((ISNULL(@IsAdmin, 0) = 1) OR (A.DivisionID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)))
AND (@DivisionID IS NULL OR A.DivisionID = @DivisionID)
AND (@CompaniesContact IS NULL OR A.Contact like '%' + @CompaniesContact + '%' OR A.Company like '%' + @CompaniesContact + '%')
AND (@Contact IS NULL OR A.EntityContactID = @Contact)
AND (@AssignToList IS NULL OR A.ActivityID IN (select ActivityID from ActivityAssignee where CharIndex(',' + convert(varchar,AssigneeID ) +',' ,  ',' + @AssignToList + ',') > 0))
AND (@AddedByList IS NULL OR CHARINDEX(','+convert(varchar,A.AddedByID)+',' , ',' +@AddedByList + ',')>0)
AND (@Departments IS NULL OR CHARINDEX(','+convert(varchar,A.DepartmentID)+',' , ',' +@Departments + ',')>0)
AND (@ShowCompleted is null OR ((@ShowCompleted = 1 AND ((A.isComplete = 1 AND ISNULL(A.ActivityOutcome,'') LIKE '%complete%')))  
OR (@ShowCompleted = 0 AND @OutComeList IS NULL AND ISNULL(A.isComplete,0) = 0 AND ISNULL(A.ActivityOutcome,'') NOT LIKE '%complete%') 
OR (@OutComeList is not null AND CharIndex(',' + convert(varchar,A.ActivityOutcomeID) +',' ,  ',' + @OutComeList + ',') > 0))) 
AND (@ActionSectionList IS NULL or CHARINDEX(','+ convert(varchar,A.ActionSectionID)+',',','+@ActionSectionList+',')>0)
AND (@TypeList IS NULL or CHARINDEX(','+ convert(varchar,A.ActivityTypeID)+',',','+@TypeList+',')>0)
AND (@Comments IS NULL OR A.Comments like '%' + @Comments + '%' OR Cast(A.ActivityID as varchar(50)) like '%' + @Comments + '%')
AND (@Subject IS NULL OR A.Subject like '%' + @Subject + '%')
AND (@DateFrom IS NULL OR CAST(A.ReminderDate as DATE) >= CAST(@DateFrom as DATE))
AND (@DateTo IS NULL OR CAST(A.ReminderDate as DATE) <= CAST(@DateTo as DATE))
AND (@DateAddedFrom IS NULL OR CAST(A.DateAdded as DATE) >= CAST(@DateAddedFrom as DATE))
AND (@DateAddedTo IS NULL OR CAST(A.DateAdded as DATE) <= CAST(@DateAddedTo as DATE))
AND ((@LeadDealName IS NOT NULL AND (A.LeadName like '%' + @LeadDealName + '%' OR A.DealName like '%' + @Comments + '%'))
OR (@LeadDealName IS NULL AND @CompanyName IS NOT NULL AND A.Company like '%' + @LeadDealName + '%')
OR (@LeadDealName IS NULL AND @CompanyName IS NULL))
AND (@ActionIDs is null or @ActionIDs = '' OR CharIndex(',' + convert(varchar,a.ActivityID) +',' ,  ',' + @ActionIDs + ',') > 0) 
) B
) outtbl

SELECT C.*
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1)


IF @IsExport='false'
BEGIN
Declare @StatusViewColumn Table
(
StatusID int,
Color nvarchar(max),
Position int
)

insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where UserID=@UserID and ClassType='actiongroup' and isListStatus=1 AND ISNULL(isHidden,0) = 0

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='actiongroup' and isListStatus=1 AND ISNULL(isHidden,0) = 0
END

select SL.StatusID,
CAST(0 as decimal(18,2)) as Value,
UPPER(SL.Status) as Status,ISNULL(SLCOUNT.Count, 0) as Count,
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from 
(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup 
where (@IsAdmin = 1 AND Class='actiongroup') OR (LookupID IN (select ActionGroupID from @ActionGroupIDs))) SL
JOIN @StatusViewColumn SVC
ON SL.StatusID = SVC.StatusID
lEFT JOIN 
(select p.ActionSectionID,
COUNT(*) as Count from #tmptbl p group by p.ActionSectionID) SLCOUNT
ON SL.StatusID=SLCOUNT.ActionSectionID
order by SVC.Position
END
END
GO