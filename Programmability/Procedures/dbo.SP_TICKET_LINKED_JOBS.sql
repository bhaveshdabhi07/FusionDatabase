SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_TICKET_LINKED_JOBS]
(@Start AS BIGINT,
@Length AS BIGINT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@TicketID int
)
AS
BEGIN
--Created by : BHAVESH DABHI
--Created date : 2020/04/09	
--Modified by : 	
--Last modified : 
--Comments    : 

if @Length = -1 Set @Length = 9223372036854775807 

Declare @Count int=0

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
JobStatusID int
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
 STUFF((SELECT Distinct ', ' + CAST(s.Firstname +' '+ s.Surname +'~'+s.StaffPicture AS VARCHAR(max)) [text()]
         FROM JobTechnician jt
		join Staff s
		ON jt.StaffID = s.StaffID
         WHERE ProjectID = p.ProjectID
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') as TechnicianWithImages,
p.DateStart,
p.DateEnd,
p.CustomerDueDate,
jt.Value as JobType,
st.Value as JobStatus,
p.ProjectStateID
From Projects p
left join lookup jt on p.ProjectTypeID = jt.LookupID
left join lookup st on p.ProjectStateID = st.LookupID
left join Tickets t on p.ProjectID = t.projectID
where (p.TicketID = @TicketID OR t.ticketID = @TicketID)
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