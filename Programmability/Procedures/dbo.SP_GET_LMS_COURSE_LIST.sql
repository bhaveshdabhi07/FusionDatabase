SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_LMS_COURSE_LIST](
@Start BIGINT = null,
@Length BIGINT = null,
@SortBy AS INT = null,
@SortOrder AS NVARCHAR(10) = null,
@RoleID AS INT,
@UserID AS INT,
@Description AS NVARCHAR(MAX) = null,
@StartDate AS datetime,
@EndDate AS datetime,
@KeyIDs AS NVARCHAR(MAX) = null,
@StatusIDs AS NVARCHAR(MAX) = null
)
AS
/***************************************************************************
Created by        :     Harsh Mehta
Created date      :     2022/06/10
Last modified by  :     
Last modified     :     
Comments		  :		
***************************************************************************/
BEGIN
if @Length = -1 Set @Length = 9223372036854775807 

Declare @Count int=0

Declare @PlanIDList Table
(
  PlanID int
)


Declare @List Table
(
[Key] varchar(50),
CourseDateID int,
CourseID int,
[RowCount] int,
CourseName varchar(5000),
Description nvarchar(MAX),
AttendeeInstruction nvarchar(MAX),
Date  datetime,
Time time(7),
DurationHours int,
DurationMinutes int,
MaxEventSize int,
Address nvarchar(max),
StatusID int,
StatusName varchar(500),
StatusColor varchar(50)
)


insert into @List
select 
Convert(varchar,lms.CourseID) + '_' + Convert(varchar,ISNULL(lcd.CourseDateID,0)) as [Key],
lcd.CourseDateID,
lms.CourseID,
0,
lms.CourseName,
lms.Description,
lms.AttendeeInstruction,
lcd.StartDate,
lcd.StartTime,
lcd.DurationHours,
lcd.DurationMinutes,
lms.MaxEventSize,
ISNULL(lms.Address1,'')+' '+ISNULL(lms.Address2,'')+' '+ISNULL(lms.Address3,'')+' '+ISNULL(lms.City,'')
		+' '+ISNULL(lms.State,'')+' ' +ISNULL(lms.Code,'')+' '+ISNULL(lms.Country,'') as Address,
		lms.StatusID,
		l.Value,
		ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = lms.StatusID AND isListStatus = 1 AND ClassType = 'CourseStatus' ),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = lms.StatusID AND isListStatus = 1 AND ClassType = 'CourseStatus'),'#000000')) as StatusColor
from LMS_COURSE_MASTER lms 
left join LMS_COURSE_DATES lcd on lms.CourseID = lcd.CourseID
left join Lookup l on lms.StatusID = l.LookupID
where 
(@Description IS NULL OR lms.CourseName LIKE '%'+@Description+'%' OR lms.Description LIKE '%'+@Description+'%') AND
((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(lcd.StartDate as date) >= CAST(@StartDate as date) AND CAST(lcd.StartDate as date) <= CAST(@EndDate as date))) AND
(@KeyIDs IS NULL OR CharIndex(',' + (Convert(varchar,lms.CourseID) + '_' + Convert(varchar,ISNULL(lcd.CourseDateID,0))) +',' ,  ',' + @KeyIDs + ',') > 0) AND
(@StatusIDs IS NULL OR CharIndex(',' + Convert(varchar,lms.StatusID) +',' ,  ',' + @StatusIDs + ',') > 0)

set @Count = (select COUNT(CourseDateID) from @List)

update @List
set [RowCount] = @Count

SELECT * from @List B
ORDER BY
CASE WHEN @SortOrder = 'asc' AND @SortBy = 0 THEN B.CourseDateID END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 0 THEN B.CourseDateID END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 1 THEN B.CourseName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 1 THEN B.CourseName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 2 THEN B.Description END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 2 THEN B.Description END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 3 THEN B.AttendeeInstruction END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 3 THEN B.AttendeeInstruction END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 4 THEN B.Date END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 4 THEN B.Date END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 5 THEN B.Time END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 5 THEN B.Time END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 6 THEN B.MaxEventSize END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 6 THEN B.MaxEventSize END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 7 THEN B.Address END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 7 THEN B.Address END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 8 THEN B.StatusName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 8 THEN B.StatusName END desc
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY


Declare @StatusViewColumn Table
(
StatusID int,
Color nvarchar(max),
Position int
)
 
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where UserID=@UserID and ClassType='CourseStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='CourseStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0
END

select SL.StatusID,
UPPER(SL.Status) as Status,
(Case WHEN SL.StatusID=0 THEN ISNULL(SL.Count,0) ELSE ISNULL(SLCOUNT.Count,0) END) as Count,
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from 
(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class='CourseStatus'
union select 0 as StatusID,@Count as Count, 'TOTAL' as Status,@Count as Value) SL
JOIN @StatusViewColumn SVC
ON SL.StatusID = SVC.StatusID
lEFT JOIN 
(select COUNT(CourseDateID) as Count,StatusID from @List 
Group by StatusID)as SLCOUNT
ON SL.StatusID=SLCOUNT.StatusID
order by SVC.Position
END
GO