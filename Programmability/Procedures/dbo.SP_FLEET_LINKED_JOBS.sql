SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_FLEET_LINKED_JOBS]
(@Start AS BIGINT,
@Length AS BIGINT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@UserID int,
@RoleID int,
@FleetID int
)
AS
BEGIN
--Created by : BHAVESH DABHI
--Created date : 2023/09/26	
--Modified by : 	
--Last modified : 
--Comments    : 

if @Length = -1 Set @Length = 9223372036854775807 

Declare @EnableJobTypeConfig varchar(50)  
set @EnableJobTypeConfig = (select SettingValue from SystemSetting where SettingName = 'LOAD_JOBS_BASED_ON_JOB_TYPES')  

Declare @Count int=0

Declare @JobList Table
(
JobID int,
[RowCount] int,
JobNo varchar(5000),
JobName varchar(5000),
Company varchar(5000),
DateCreated Datetime,
EntityContacts varchar(5000),
TechnicianWithImages varchar(5000),
DateCompleted datetime,
JobType varchar(5000),
JobSubType varchar(5000),
JobStatus varchar(5000),
StatusColour varchar(50),
JobStatusID int
)

INSERT INTO @JobList
SElect DISTINCT
p.ProjectID,
0,
CONVERT(varchar(50),p.ProjectID) as JobNo,
p.ProjectName,
e.Company,
p.DateAdded,
STUFF((SELECT ', ' + CAST(ISNULL(ec.Firstname,'')+' '+ISNULL(ec.Surname,'') AS VARCHAR(max)) [text()]
         FROM ProjContacts pc
join EntityContact ec
ON pc.EntityContactID = ec.EntityContactID
         WHERE ProjectID = p.ProjectID
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as EntityContact,
 STUFF((SELECT Distinct ', ' + CAST(s.Firstname +' '+ s.Surname +'~'+s.StaffPicture AS VARCHAR(max)) [text()]
         FROM JobTechnician jt
		join Staff s
		ON jt.StaffID = s.StaffID
         WHERE ProjectID = p.ProjectID
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as TechnicianWithImages,
p.DateCompleted,
jt.Value as JobType,
jst.Value as JobSubType,
st.Value as JobStatus,
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = P.ProjectStateID AND isListStatus = 1 AND ClassType = 'ProjectState' and ((@EnableJobTypeConfig = 'TRUE' AND LinkTo = P.ProjectTypeID) OR (@EnableJobTypeConfig = 'FALSE' AND LinkTo IS NULL)) ),  
   ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = P.ProjectStateID AND isListStatus = 1 AND ClassType = 'ProjectState' and ((@EnableJobTypeConfig = 'TRUE' AND LinkTo = P.ProjectTypeID) OR (@EnableJobTypeConfig = 'FALSE' AND LinkTo IS NULL)) ),'#000000')) as StatusColor,
p.ProjectStateID
From Projects p
left join Entity e on p.EntityID = e.EntityID
left join lookup jt on p.ProjectTypeID = jt.LookupID
left join LinkLookup jst on p.ProjectSubTypeID = jst.LinkLookupID
left join lookup st on p.ProjectStateID = st.LookupID
where p.isJob = 1 AND p.Vehicle = @FleetID

set @Count = (select COUNT(JobID) from @JobList)

update @JobList
set [RowCount] = @Count

select * from @JobList q
order by
CASE WHEN @SortBy = 0 AND @SortOrder is null
THEN JobID END DESC,
CASE WHEN @SortBy = 1 AND @SortOrder = 'asc'
THEN JobNo END ASC,
  CASE WHEN @SortBy = 1 AND @SortOrder = 'desc'
THEN JobNo END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'asc'
THEN JobName END ASC,
  CASE WHEN @SortBy = 2 AND @SortOrder = 'desc'
THEN JobName END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'asc'
THEN Company END ASC,
  CASE WHEN @SortBy = 3 AND @SortOrder = 'desc'
THEN Company END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'asc'
THEN JobType END ASC,
  CASE WHEN @SortBy = 4 AND @SortOrder = 'desc'
THEN JobType END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'asc'
THEN JobSubType END ASC,
  CASE WHEN @SortBy = 5 AND @SortOrder = 'desc'
THEN JobSubType END DESC,
CASE WHEN @SortBy = 6 AND @SortOrder = 'asc'
THEN JobStatus END ASC,
  CASE WHEN @SortBy = 6 AND @SortOrder = 'desc'
THEN JobStatus END DESC,
CASE WHEN @SortBy = 7 AND @SortOrder = 'asc'
THEN TechnicianWithImages END ASC,
  CASE WHEN @SortBy = 7 AND @SortOrder = 'desc'
THEN TechnicianWithImages END DESC,
CASE WHEN @SortBy = 8 AND @SortOrder = 'asc'
THEN DateCreated END ASC,
  CASE WHEN @SortBy = 8 AND @SortOrder = 'desc'
THEN DateCreated END DESC,
CASE WHEN @SortBy = 9 AND @SortOrder = 'asc'
THEN DateCompleted END ASC,
  CASE WHEN @SortBy = 9 AND @SortOrder = 'desc'
THEN DateCompleted END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

END
GO