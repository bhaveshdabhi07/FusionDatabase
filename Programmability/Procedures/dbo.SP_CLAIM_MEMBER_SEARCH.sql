SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_CLAIM_MEMBER_SEARCH]
(
@Start AS INT,
@Length AS INT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@BasicData NVARCHAR(MAX)
)
AS
----------------------------------------------------------
--Created By : Bhavesh Dabhi
--Created Date : 2021-05-07
--Modified By : 
--Modified Date : 
--Comments : 
----------------------------------------------------------

BEGIN

if @Start IS NULL Set @Start = 0

if @Length = 0 Set @Length = 2147483647

if @SortDir IS NULL Set @SortDir = 'desc'

if @SortColumn IS NULL Set @SortColumn = 0

Declare @Count int=0

Declare @MemberList Table
(
MemberID int,
[RowCount] int,
MemberNo varchar(5000),
MemberName varchar(5000),
IDNumber varchar(5000),
Email varchar(5000)
)

INSERT INTO @MemberList
Select
m.MemberID,
0,
m.MemberNo,
ec.FirstName + ' ' + ec.Surname as MemberName,
ec.IDNumber,
ec.Email
From Member m
Left Join EntityContact ec
ON m.EntityContactID = ec.EntityContactID
Where ISNULL(ec.InActive,0) = 0
AND (@BasicData IS NULL AND ISNULL(m.MemberOfSickFund,0) = 1
OR m.MemberNo LIKE '%'+@BasicData+'%' 
OR ec.FirstName LIKE '%'+@BasicData+'%' 
OR ec.Surname LIKE '%'+@BasicData+'%' 
OR ec.IDNumber LIKE '%'+@BasicData+'%'
OR ec.Email LIKE '%'+@BasicData+'%')

set @Count = (select COUNT(MemberID) from @MemberList)

update @MemberList
set [RowCount] = @Count


select * from @MemberList B
ORDER BY
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.MemberID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.MemberID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.MemberNo END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.MemberNo END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.MemberName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.MemberName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.IDNumber END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.IDNumber END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.Email END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.Email END desc
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
END
GO