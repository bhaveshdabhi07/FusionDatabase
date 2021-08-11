SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_ONBOARD_REGISTRATION_LIST](
@Start AS BIGINT,
@Length AS BIGINT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@Name AS Nvarchar(max),
@EmailMobile AS Nvarchar(max),
@StartDate as Datetime,
@EndDate as Datetime,
@HasCriminalRecord AS Nvarchar(max),
@AllowCriminalRecord AS Nvarchar(max)
)
AS 
--Created by : BHAVESH DABHI
--Created date : 2020/10/22
--Modified by : MUBIN SAIYED
--Last modified : Added two column hascriminalrecord,allowcriminial record
--Comments    : 
BEGIN
set @HasCriminalRecord=REPLACE(@HasCriminalRecord, 'Yes', '1');
set @HasCriminalRecord=REPLACE(@HasCriminalRecord, 'No', '0');

set @AllowCriminalRecord=REPLACE(@AllowCriminalRecord, 'Yes', '1');
set @AllowCriminalRecord=REPLACE(@AllowCriminalRecord, 'No', '0');

if @Length = -1 Set @Length = 9223372036854775807 

Declare @Count int=0
Declare @RegList Table
(
ID int,
[RowCount] int,
Firstname varchar(5000),
Surname varchar(5000),
Email varchar(5000),
MobileNo varchar(5000),
CreatedDate datetime,
HasCriminalRecord bit null,
AllowCriminialRecord bit null,
StaffPic varchar(5000)
)


INSERT INTO @RegList(ID,[RowCount],Firstname,Surname,Email,MobileNo,CreatedDate,HasCriminalRecord,AllowCriminialRecord,StaffPic)
select r.ID,0,r.Firstname,r.Surname,r.Email,r.MobileNo,r.CreatedDate,r.HasCriminalRecord,
r.AllowCriminialRecord, sd.StaffPicture as StaffPic
from Register r
left join StaffDetails sd on r.ID = sd.CreatedBy
where
(@StartDate IS NULL OR CAST(r.CreatedDate as DATE) >= CAST(@StartDate as DATE))
and (@EndDate IS NULL OR CAST(r.CreatedDate as DATE) <= CAST(@EndDate as DATE))
and (@Name IS NULL OR r.Firstname LIKE '%' + @Name + '%' OR r.Surname LIKE '%' + @Name + '%')
and (@EmailMobile IS NULL OR r.Email LIKE '%' + @EmailMobile + '%' OR r.MobileNo LIKE '%' + @EmailMobile + '%')
and (@HasCriminalRecord is null or @HasCriminalRecord = '' OR CharIndex(',' + convert(varchar,ISNULL(r.HasCriminalRecord,'0') ) +',' ,  ',' + @HasCriminalRecord + ',') > 0)
and (@AllowCriminalRecord is null or @AllowCriminalRecord = '' OR CharIndex(',' + convert(varchar,ISNULL(r.AllowCriminialRecord,'0') ) +',' ,  ',' + @AllowCriminalRecord + ',') > 0)
set @Count = (select COUNT(ID) from @RegList)

update @RegList
set [RowCount] = @Count


select * from @RegList q
order by
CASE WHEN @SortBy = 0 AND @SortOrder is null
THEN ID END DESC,
CASE WHEN @SortBy = 1 AND @SortOrder = 'asc'
THEN Firstname END ASC,
  CASE WHEN @SortBy = 1 AND @SortOrder = 'desc'
THEN Firstname END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'asc'
THEN Surname END ASC,
  CASE WHEN @SortBy = 2 AND @SortOrder = 'desc'
THEN Surname END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'asc'
THEN Email END ASC,
  CASE WHEN @SortBy = 3 AND @SortOrder = 'desc'
THEN Email END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'asc'
THEN MobileNo END ASC,
  CASE WHEN @SortBy = 4 AND @SortOrder = 'desc'
THEN MobileNo END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'asc'
THEN CreatedDate END ASC,
  CASE WHEN @SortBy = 5 AND @SortOrder = 'desc'
THEN CreatedDate END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

END
GO