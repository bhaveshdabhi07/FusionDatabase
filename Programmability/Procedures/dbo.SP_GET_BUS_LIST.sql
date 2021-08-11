SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_GET_BUS_LIST]
(
@Start BIGINT = null,
@Length BIGINT = null,
@SortBy AS INT = null,
@SortOrder AS NVARCHAR(10) = null,
@RoleID AS INT,
@UserID AS INT,
@BusName AS VARCHAR(5000) = null,
@BusMake AS VARCHAR(5000) = null,
@BusNo AS VARCHAR(5000) = null,
@StatusList AS NVARCHAR(MAX) = null
)
AS
/***************************************************************************
Created by        :     Bhavesh Dabhi 
Created date      :     2019/11/25
Last modified by  :     Bhavesh Dabhi 
Last modified     :     2019/11/26
Comments		  :		Added filters and total blocks
***************************************************************************/
BEGIN
if @Length = -1 Set @Length = 9223372036854775807 

Declare @Count int=0

Declare @BusList Table
(
BusID int,
[RowCount] int,
BusName varchar(5000),
BusMake varchar(5000),
BusNo  varchar(5000),
RegistrationNo  varchar(5000),
NoOfSeats int,
Notes nvarchar(max),
AddedBy varchar(5000),
DateAdded datetime,
StatusID int,
StatusName varchar(5000)
)

insert into @BusList(BusID,[RowCount],BusName,BusMake,BusNo,RegistrationNo,NoOfSeats,Notes,AddedBy,DateAdded,StatusID,StatusName)
select 
bd.BusID,
0,
bd.BusName,
bd.BusMake,
bd.BusNo,
bd.RegistrationNo,
bd.NoOfSeats,
bd.Notes,
u.FirstName +' '+u.Surname as AddedBy,
bd.DateAdded,
bd.StatusID,
l.Value as StatusName
from BusDetails bd
join Users u on bd.AddedBy = u.UserID
left join Lookup l on bd.StatusID = l.LookupID
where 
(@BusName IS NULL OR bd.BusName LIKE '%'+@BusName+'%') AND
(@BusMake IS NULL OR bd.BusMake LIKE '%'+@BusMake+'%') AND
(@BusNo IS NULL OR bd.BusNo LIKE '%'+@BusNo+'%' OR bd.RegistrationNo LIKE '%'+@BusNo+'%') AND
(@StatusList IS NULL OR CharIndex(',' + convert(varchar,bd.StatusID) +',' ,  ',' + @StatusList + ',') > 0)


set @Count = (select COUNT(BusID) from @BusList)

update @BusList
set [RowCount] = @Count


SELECT * from @BusList B
ORDER BY
CASE WHEN @SortOrder = 'asc' AND @SortBy = 0 THEN B.BusID END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 0 THEN B.BusID END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 1 THEN B.BusName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 1 THEN B.BusName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 2 THEN B.BusMake END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 2 THEN B.BusMake END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 3 THEN B.BusNo END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 3 THEN B.BusNo END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 4 THEN B.RegistrationNo END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 4 THEN B.RegistrationNo END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 5 THEN B.NoOfSeats END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 5 THEN B.NoOfSeats END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 6 THEN B.Notes END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 6 THEN B.Notes END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 7 THEN B.AddedBy END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 7 THEN B.AddedBy END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 8 THEN B.DateAdded END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 8 THEN B.DateAdded END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 9 THEN B.StatusName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 9 THEN B.StatusName END desc,
CASE WHEN @SortOrder is null AND @SortBy = 0 THEN B.DateAdded END desc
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
where UserID=@UserID and ClassType='BusStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='BusStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0
END

select SL.StatusID,
UPPER(SL.Status) as Status,
(Case WHEN SL.StatusID=0 THEN ISNULL(SL.Count,0) ELSE ISNULL(SLCOUNT.Count,0) END) as Count,
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from 
(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class='BusStatus'
union select 0 as StatusID,@Count as Count, 'TOTAL' as Status,@Count as Value) SL
JOIN @StatusViewColumn SVC
ON SL.StatusID = SVC.StatusID
lEFT JOIN 
(select COUNT(BusID) as Count,StatusID from @BusList 
Group by StatusID)as SLCOUNT
ON SL.StatusID=SLCOUNT.StatusID
order by SVC.Position
END
GO