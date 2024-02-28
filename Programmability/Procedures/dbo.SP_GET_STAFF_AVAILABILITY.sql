SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_STAFF_AVAILABILITY]
(@Start AS BIGINT,
@Length AS BIGINT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@BasicData as Nvarchar(max)
)
AS
BEGIN
--Created by : BHAVESH DABHI
--Created date : 2023/10/30	
--Modified by : 
--Last modified : 
--Comments    : 

if @Length = -1 Set @Length = 9223372036854775807 

Declare @Count int=0

IF OBJECT_ID(N'tempdb..#StaffList', 'U') IS NOT NULL BEGIN DROP TABLE #StaffList END
CREATE TABLE #StaffList
(
ID int Identity(1,1),
StaffAvailabilityID int,
StaffID int,
StaffName varchar(5000),
StaffPicture varchar(5000),
FromDate datetime,
ToDate datetime,
ShiftTypeID	int,
ShiftType varchar(100),
JobRoles varchar(5000),
StaffAvailabilityStatus varchar(100)
)

INSERT INTO #StaffList
SElect DISTINCT
bsa.StaffAvailabilityID,
s.StaffID,
s.Firstname + ' ' + ISNULL(s.Surname,'') as StaffName,
s.StaffPicture,
bsa.FromDate,
bsa.ToDate,
bsa.ShiftTypeID,
l.Value,
STUFF((SELECT ', ' + CAST(Value AS VARCHAR(10)) [text()]
         FROM StaffJobRoleMapping jr
		 join Lookup rn on jr.JobRoleID=rn.LookupID 
         WHERE StaffID = bsa.StaffID
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') JobRoles,
st.Value
From BookingStaffAvailability bsa
join Staff s on bsa.StaffID = s.StaffID
left join Lookup l on bsa.ShiftTypeID = l.LookupID
left join Lookup st on bsa.StaffAvailabilityStatusID = st.LookupID
where ISNULL(s.isActive,0) = 1 AND 
(@BasicData IS NULL OR s.Firstname LIKE '%'+@BasicData+'%' OR s.Surname LIKE '%'+@BasicData+'%' OR s.StaffNum LIKE '%'+@BasicData+'%') 


select * from #StaffList q
order by
CASE WHEN @SortColumn = 0 AND @SortDir = 'asc'
THEN StaffName END ASC,
  CASE WHEN @SortColumn = 0 AND @SortDir = 'desc'
THEN StaffName END DESC,
CASE WHEN @SortColumn = 1 AND @SortDir = 'asc'
THEN ShiftType END ASC,
  CASE WHEN @SortColumn = 1 AND @SortDir = 'desc'
THEN ShiftType END DESC,
CASE WHEN @SortColumn = 2 AND @SortDir = 'asc'
THEN FromDate END ASC,
  CASE WHEN @SortColumn = 2 AND @SortDir = 'desc'
THEN FromDate END DESC,
CASE WHEN @SortColumn = 3 AND @SortDir = 'asc'
THEN ToDate END ASC,
  CASE WHEN @SortColumn = 3 AND @SortDir = 'desc'
THEN ToDate END DESC,
CASE WHEN @SortColumn = 4 AND @SortDir = 'asc'
THEN JobRoles END ASC,
  CASE WHEN @SortColumn = 4 AND @SortDir = 'desc'
THEN JobRoles END DESC,
CASE WHEN @SortColumn = 5 AND @SortDir = 'asc'
THEN StaffAvailabilityStatus END ASC,
  CASE WHEN @SortColumn = 5 AND @SortDir = 'desc'
THEN StaffAvailabilityStatus END DESC,
CASE WHEN @SortColumn = 0 AND @SortDir = ''
THEN FromDate END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

select COUNT(*) from #StaffList

END
GO