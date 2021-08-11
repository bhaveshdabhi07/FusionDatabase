SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_CLAIM_PRACTITIONER_SEARCH]
(
@Start AS BIGINT,
@Length AS BIGINT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@BasicData NVARCHAR(MAX),
@Type NVARCHAR(MAX),
@SpecialityCode NVARCHAR(MAX)
)
AS
----------------------------------------------------------
--Created By : Bhavesh Dabhi
--Created Date : 2021-04-15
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

Declare @PractList Table
(
PractitionerID int,
[RowCount] int,
PractitionerCode varchar(5000),
Type varchar(5000),
SpecialityCode varchar(5000),
PracticeName varchar(5000),
DoctorsName varchar(5000),
TelNumber varchar(5000),
Email varchar(5000)
)


INSERT INTO @PractList
Select
p.PractitionerID,
0,
p.PractitionerCode,
mt.Value as Type,
ms.Value as SpecialityCode,
p.PracticeName,
p.DoctorsName,
p.TelNumber,
p.Email
From Practitioner p
left join Lookup mt on p.MedicalTypeID = mt.LookupID
left join LinkLookup ms on p.MedicalSpecialityID = ms.LinkLookupID
Where (@BasicData IS NULL 
OR p.PractitionerCode LIKE '%'+@BasicData+'%' 
OR p.PracticeName LIKE '%'+@BasicData+'%' 
OR p.DoctorsName LIKE '%'+@BasicData+'%'
OR p.TelNumber LIKE '%'+@BasicData+'%'
OR p.Email LIKE '%'+@BasicData+'%')
AND (@Type is null OR CharIndex(',' + convert(varchar,p.MedicalTypeID) +',' ,  ',' + @Type + ',') > 0)
AND (@SpecialityCode is null OR CharIndex(',' + convert(varchar,p.MedicalSpecialityID) +',' ,  ',' + @SpecialityCode + ',') > 0)

set @Count = (select COUNT(PractitionerID) from @PractList)

update @PractList
set [RowCount] = @Count

select * from @PractList B
ORDER BY
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.PractitionerID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.PractitionerID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.PractitionerCode END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.PractitionerCode END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.PracticeName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.PracticeName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.DoctorsName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.DoctorsName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.Type END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.Type END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.SpecialityCode END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.SpecialityCode END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.TelNumber END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.TelNumber END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.Email END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.Email END desc
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

END
GO