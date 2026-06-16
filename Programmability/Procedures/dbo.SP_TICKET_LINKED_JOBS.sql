SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_TICKET_LINKED_JOBS]
(@Start AS BIGINT,
@Length AS BIGINT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@TicketID int = null,
@RoleID AS INT,
@UserID AS INT,
@DocID int = null
)
AS
BEGIN
--Created by : BHAVESH DABHI
--Created date : 2020/04/09	
--Modified by : Hemendra
--Last modified : 2026/06/16
--Comments    :  Added Table TicketProjectLink for multiple jobs link to Ticket

if @Length = -1 Set @Length = 9223372036854775807 

Declare @Count int=0

Declare @EnableJobTypeConfig varchar(50)
set @EnableJobTypeConfig = (select SettingValue from SystemSetting where SettingName = 'LOAD_JOBS_BASED_ON_JOB_TYPES')

Declare @JobList Table
(
JobID int,
[RowCount] int,
JobNo varchar(5000),
DateCreated Datetime,
EntityContacts varchar(5000),
TechnicianWithImages varchar(5000),
DateStart datetime,
DateEnd datetime,
DueDate datetime,
JobType varchar(5000),
JobStatus varchar(5000),
JobStatusID int,
StatusColour varchar(5000)
)

INSERT INTO @JobList
SElect DISTINCT
p.ProjectID,
0,
CONVERT(varchar(50),p.ProjectID) as JobNo,
p.DateAdded,
STUFF((SELECT ', ' + CAST(ISNULL(ec.Firstname,'')+' '+ISNULL(ec.Surname,'') AS VARCHAR(max)) [text()]
         FROM ProjContacts pc
join EntityContact ec
ON pc.EntityContactID = ec.EntityContactID
         WHERE ProjectID = p.ProjectID
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as EntityContact,
 STUFF((SELECT Distinct ', ' + CAST(ISNULL(s.Firstname,'') +' '+ ISNULL(s.Surname,'') +'~'+ISNULL(s.StaffPicture,'') AS VARCHAR(max)) [text()]
         FROM JobTechnician jt
		join Staff s
		ON jt.StaffID = s.StaffID
         WHERE ProjectID = p.ProjectID AND jt.IsTechnician=1
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as TechnicianWithImages,
p.DateStart,
p.DateEnd,
p.CustomerDueDate,
jt.Value as JobType,
st.Value as JobStatus,
p.ProjectStateID,
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = P.ProjectStateID AND isListStatus = 1 AND ClassType = 'ProjectState' and ((@EnableJobTypeConfig = 'TRUE' AND LinkTo = p.ProjectTypeID ) OR (@EnableJobTypeConfig = 'FALSE' AND LinkTo IS NULL)) ),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = P.ProjectStateID AND isListStatus = 1 AND ClassType = 'ProjectState' and ((@EnableJobTypeConfig = 'TRUE' AND LinkTo = p.ProjectTypeID) OR (@EnableJobTypeConfig = 'FALSE' AND LinkTo IS NULL)) ),'#000000')) as StatusColour
FROM Projects p
LEFT JOIN Lookup jt ON p.ProjectTypeID = jt.LookupID
LEFT JOIN Lookup st ON p.ProjectStateID = st.LookupID
LEFT JOIN TicketProjectLink tpl  ON p.ProjectID = tpl.ProjectID
LEFT JOIN ManufactureJobLink mjl  ON p.ProjectID = mjl.ProjectID AND mjl.AccMANUFACTUREID = @DocID
WHERE (@TicketID IS NULL OR tpl.TicketID = @TicketID)
AND (@DocID IS NULL OR mjl.ProjectID IS NOT NULL)
AND p.isJob = 1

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
THEN DateCreated END ASC,
  CASE WHEN @SortBy = 2 AND @SortOrder = 'desc'
THEN DateCreated END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'asc'
THEN EntityContacts END ASC,
  CASE WHEN @SortBy = 3 AND @SortOrder = 'desc'
THEN EntityContacts END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'asc'
THEN TechnicianWithImages END ASC,
  CASE WHEN @SortBy = 4 AND @SortOrder = 'desc'
THEN TechnicianWithImages END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'asc'
THEN DateStart END ASC,
  CASE WHEN @SortBy = 5 AND @SortOrder = 'desc'
THEN DateStart END DESC,
CASE WHEN @SortBy = 6 AND @SortOrder = 'asc'
THEN DateEnd END ASC,
  CASE WHEN @SortBy = 6 AND @SortOrder = 'desc'
THEN DateEnd END DESC,
CASE WHEN @SortBy = 7 AND @SortOrder = 'asc'
THEN DueDate END ASC,
  CASE WHEN @SortBy = 7 AND @SortOrder = 'desc'
THEN DueDate END DESC,
CASE WHEN @SortBy = 8 AND @SortOrder = 'asc'
THEN JobType END ASC,
  CASE WHEN @SortBy = 8 AND @SortOrder = 'desc'
THEN JobType END DESC,
CASE WHEN @SortBy = 9 AND @SortOrder = 'asc'
THEN JobStatus END ASC,
  CASE WHEN @SortBy = 9 AND @SortOrder = 'desc'
THEN JobStatus END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

END
GO