SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_FLEET_GET_VEHICLE_LIST] --@RoleID = 1, @UserID =1,@Start = 0 ,@Length = 999999
(
@Start BIGINT = null,
@Length BIGINT = null,
@SortBy AS INT = null,
@SortOrder AS NVARCHAR(10) = null,
@RoleID AS INT,
@UserID AS INT,
@RegNum AS NVARCHAR(MAX) = null,
@Groups AS NVARCHAR(MAX) = null,
@Segmets AS NVARCHAR(MAX) = null,
@Category AS NVARCHAR(MAX) = null,
@ObjectTypes AS NVARCHAR(MAX) = null,
@EngineNumber AS NVARCHAR(MAX) = null,
@StatusList AS NVARCHAR(MAX) = null,
@FullDescription AS NVARCHAR(MAX) = null
)
AS
/***************************************************************************
Created by        :     Jignesh Patel
Created date      :     2022/04/04
Last modified by  :     Jignesh Patel 
Last modified     :     2022/04/04
Comments		  :		new get data sp
***************************************************************************/
BEGIN
if @Length = -1 Set @Length = 9223372036854775807 

Declare @Count int=0

Declare @List Table
(
FleetID int,
[RowCount] int,
SegmentName  varchar(5000),
GroupName  varchar(5000),
RegistrationNo  varchar(5000),
EngineNumber varchar(5000),
ObjectTypeName varchar(5000),
CostCentreName varchar(5000),
Manufacturer varchar(5000),
BodyType varchar(5000),
ManufactureDate datetime null,
ModifiedByName varchar(2000),
ModifiedByPic varchar(max),
ModifiedDate  datetime null,
CategoryName varchar(5000),
StatusID int null,
StatusName varchar(5000),
FullDescription varchar(max)
)

insert into @List(FleetID,[RowCount],
SegmentName,GroupName,RegistrationNo,
EngineNumber,ObjectTypeName,
CostCentreName,Manufacturer,BodyType,
ManufactureDate,ModifiedByName,ModifiedByPic,ModifiedDate,CategoryName,StatusID,StatusName,FullDescription)
select 
bd.fleetID,
0,
s.Value as SegmentName,
g.Value as GroupName,
bd.RegNum,
bd.EngineNumber,
ot.Value as ObjectTypeName,
rc.Value as CostCentreName,
m.Value as Manufacturer,
bt.Value as BodyType,
bd.ManufactureDate,
u.FirstName +' '+u.Surname as ModifiedByName,
stf.StaffPicture,
bd.ModiifiedDate,
c.Value as CategoryName,
bd.StatusID,
st.Value as StatusName,
bd.FullDescription
from FleetDetails bd
left join Users u on bd.ModifiedBy = u.UserID
LEFT join Staff stf on u.StaffID = stf.StaffID
left join Lookup c on bd.CategoryID = c.LookupID
left join Lookup ot on bd.ObjectTypeID = ot.LookupID
left join Lookup rc on bd.CostCentreID = rc.LookupID
left join Lookup g on bd.GroupID = g.LookupID
left join Lookup s on bd.SegmentID = s.LookupID
left join Lookup st on bd.StatusID = st.LookupID
left join Lookup m on bd.ManufacturerID = m.LookupID
left join Lookup bt on bd.BodyTypeID = bt.LookupID
where 
(@Category IS NULL OR CharIndex(',' + convert(varchar,bd.CategoryID) +',' ,  ',' + @Category + ',') > 0) AND
(@Segmets IS NULL OR CharIndex(',' + convert(varchar,bd.SegmentID) +',' ,  ',' + @Segmets + ',') > 0) AND
(@Groups IS NULL OR CharIndex(',' + convert(varchar,bd.GroupID) +',' ,  ',' + @Groups + ',') > 0) AND
(@ObjectTypes IS NULL OR CharIndex(',' + convert(varchar,bd.ObjectTypeID) +',' ,  ',' + @ObjectTypes + ',') > 0) AND
(@RegNum IS NULL OR bd.RegNum LIKE '%'+@RegNum+'%') AND
(@EngineNumber IS NULL OR bd.EngineNumber LIKE '%'+@EngineNumber+'%') AND
(@StatusList IS NULL OR CharIndex(',' + convert(varchar,bd.StatusID) +',' ,  ',' + @StatusList + ',') > 0) AND
(@FullDescription IS NULL OR bd.FullDescription LIKE '%'+@FullDescription+'%')


set @Count = (select COUNT(FleetID) from @List)

update @List
set [RowCount] = @Count

SELECT * from @List B
ORDER BY
CASE WHEN @SortOrder = 'asc' AND @SortBy = 0 THEN B.FleetID END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 0 THEN B.FleetID END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 1 THEN B.RegistrationNo END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 1 THEN B.RegistrationNo END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 2 THEN B.EngineNumber END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 2 THEN B.EngineNumber END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 3 THEN B.SegmentName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 3 THEN B.SegmentName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 4 THEN B.CategoryName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 4 THEN B.CategoryName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 5 THEN B.GroupName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 5 THEN B.GroupName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 6 THEN B.ObjectTypeName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 6 THEN B.ObjectTypeName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 7 THEN B.Manufacturer END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 7 THEN B.Manufacturer END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 8 THEN B.BodyType END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 8 THEN B.BodyType END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 9 THEN B.CostCentreName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 9 THEN B.CostCentreName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 10 THEN B.ModifiedDate END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 10 THEN B.ModifiedDate END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 11 THEN B.ModifiedByName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 11 THEN B.ModifiedByName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 12 THEN B.StatusName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 12 THEN B.StatusName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 12 THEN B.FullDescription END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 12 THEN B.FullDescription END desc,
CASE WHEN @SortOrder is null AND @SortBy = 0 THEN B.ModifiedDate END desc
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
where UserID=@UserID and ClassType='FleetStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='FleetStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0
END

select SL.StatusID,
UPPER(SL.Status) as Status,
(Case WHEN SL.StatusID=0 THEN ISNULL(SL.Count,0) ELSE ISNULL(SLCOUNT.Count,0) END) as Count,
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from 
(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class='FleetStatus'
union select 0 as StatusID,@Count as Count, 'TOTAL' as Status,@Count as Value) SL
JOIN @StatusViewColumn SVC
ON SL.StatusID = SVC.StatusID
lEFT JOIN 
(select COUNT(FleetID) as Count,StatusID from @List 
Group by StatusID)as SLCOUNT
ON SL.StatusID=SLCOUNT.StatusID
order by SVC.Position
END
GO