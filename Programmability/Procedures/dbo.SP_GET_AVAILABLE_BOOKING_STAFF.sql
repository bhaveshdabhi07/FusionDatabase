SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_AVAILABLE_BOOKING_STAFF]
(@Start AS BIGINT,
@Length AS BIGINT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@BasicData as Nvarchar(max),
@JobRoles as Nvarchar(max),
@SelectedJobRoles as Nvarchar(max)
)
AS
BEGIN
--Created by : BHAVESH DABHI
--Created date : 2023/10/02	
--Modified by : 	
--Last modified : 
--Comments    : 

if @Length = -1 Set @Length = 9223372036854775807 

Declare @Count int=0

Declare @StaffIDs Table
(
  StaffID int
)

IF(@JobRoles IS NOT NULL)
BEGIN
	insert into @StaffIDs
	select StaffID from StaffJobRoleMapping where CharIndex(',' + convert(varchar,JobRoleID) +',' ,  ',' + @JobRoles + ',') > 0
END
ELSE
BEGIN
	insert into @StaffIDs
	select StaffID from StaffJobRoleMapping where CharIndex(',' + convert(varchar,JobRoleID) +',' ,  ',' + @SelectedJobRoles + ',') > 0
END

Declare @StaffList Table
(
StaffID int,
StaffName varchar(5000),
StaffNum varchar(5000),
StaffPicture varchar(5000),
JobRoles varchar(5000)
)

INSERT INTO @StaffList
SElect DISTINCT
s.StaffID,
s.Firstname + ' ' + ISNULL(s.Surname,'') as StaffName,
s.StaffNum,
s.StaffPicture,
STUFF((SELECT ', ' + CAST(ISNULL(l.Value,'') AS VARCHAR(max)) [text()]
         FROM StaffJobRoleMapping sjm
join Lookup l
ON sjm.JobRoleID = l.LookupID
         WHERE sjm.StaffID = s.StaffID AND CharIndex(',' + convert(varchar,sjm.JobRoleID) +',' ,  ',' + @SelectedJobRoles + ',') > 0
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as JobRoles
From Staff s
where ISNULL(s.isActive,0) = 1 AND 
(@BasicData IS NULL OR s.Firstname LIKE '%'+@BasicData+'%' OR s.Surname LIKE '%'+@BasicData+'%' OR s.StaffNum LIKE '%'+@BasicData+'%') AND
(@JobRoles IS NULL OR s.StaffID IN (select StaffID from @StaffIDs)) AND
(@SelectedJobRoles IS NULL OR s.StaffID IN (select StaffID from @StaffIDs))


select * from @StaffList q
order by
CASE WHEN @SortColumn = 0 AND @SortDir is null
THEN StaffID END DESC,
CASE WHEN @SortColumn = 1 AND @SortDir = 'asc'
THEN StaffName END ASC,
  CASE WHEN @SortColumn = 1 AND @SortDir = 'desc'
THEN StaffName END DESC,
CASE WHEN @SortColumn = 2 AND @SortDir = 'asc'
THEN StaffNum END ASC,
  CASE WHEN @SortColumn = 2 AND @SortDir = 'desc'
THEN StaffNum END DESC,
CASE WHEN @SortColumn = 3 AND @SortDir = 'asc'
THEN JobRoles END ASC,
  CASE WHEN @SortColumn = 3 AND @SortDir = 'desc'
THEN JobRoles END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

select COUNT(*) from @StaffList

END
GO