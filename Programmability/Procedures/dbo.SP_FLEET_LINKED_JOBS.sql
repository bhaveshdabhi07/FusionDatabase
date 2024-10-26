SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_FLEET_LINKED_JOBS]
(@Start AS BIGINT,
@Length AS BIGINT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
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
         WHERE ProjectID = p.ProjectID and jt.IsTechnician='true'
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

select * from @JobList q
order by
CASE WHEN @SortColumn = 0 AND @SortDir is null
THEN JobID END DESC,
CASE WHEN @SortColumn = 1 AND @SortDir = 'asc'
THEN JobNo END ASC,
  CASE WHEN @SortColumn = 1 AND @SortDir = 'desc'
THEN JobNo END DESC,
CASE WHEN @SortColumn = 2 AND @SortDir = 'asc'
THEN JobName END ASC,
  CASE WHEN @SortColumn = 2 AND @SortDir = 'desc'
THEN JobName END DESC,
CASE WHEN @SortColumn = 3 AND @SortDir = 'asc'
THEN Company END ASC,
  CASE WHEN @SortColumn = 3 AND @SortDir = 'desc'
THEN Company END DESC,
CASE WHEN @SortColumn = 4 AND @SortDir = 'asc'
THEN JobType END ASC,
  CASE WHEN @SortColumn = 4 AND @SortDir = 'desc'
THEN JobType END DESC,
CASE WHEN @SortColumn = 5 AND @SortDir = 'asc'
THEN JobSubType END ASC,
  CASE WHEN @SortColumn = 5 AND @SortDir = 'desc'
THEN JobSubType END DESC,
CASE WHEN @SortColumn = 6 AND @SortDir = 'asc'
THEN JobStatus END ASC,
  CASE WHEN @SortColumn = 6 AND @SortDir = 'desc'
THEN JobStatus END DESC,
CASE WHEN @SortColumn = 7 AND @SortDir = 'asc'
THEN TechnicianWithImages END ASC,
  CASE WHEN @SortColumn = 7 AND @SortDir = 'desc'
THEN TechnicianWithImages END DESC,
CASE WHEN @SortColumn = 8 AND @SortDir = 'asc'
THEN DateCreated END ASC,
  CASE WHEN @SortColumn = 8 AND @SortDir = 'desc'
THEN DateCreated END DESC,
CASE WHEN @SortColumn = 9 AND @SortDir = 'asc'
THEN DateCompleted END ASC,
  CASE WHEN @SortColumn = 9 AND @SortDir = 'desc'
THEN DateCompleted END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

select COUNT(*) from @JobList

END
GO