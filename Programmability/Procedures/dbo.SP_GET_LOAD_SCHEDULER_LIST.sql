SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_GET_LOAD_SCHEDULER_LIST](
@Start BIGINT = null,
@Length BIGINT = null,
@SortBy AS INT = null,
@SortOrder AS NVARCHAR(10) = null,
@RoleID AS INT,
@UserID AS INT,
@PlanDescription AS NVARCHAR(MAX) = null,
@Vehicle AS NVARCHAR(MAX) = null,
@PlanNo AS NVARCHAR(MAX) = null,
@Division AS NVARCHAR(MAX) = null,
@Loader AS NVARCHAR(MAX) = null,
@Driver AS NVARCHAR(MAX) = null,
@CrewMember AS NVARCHAR(MAX) = null,
@Type AS NVARCHAR(MAX) = null,
@Status AS NVARCHAR(MAX) = null,
@Manager AS NVARCHAR(MAX) = null,
@Route AS NVARCHAR(MAX) = null,
@PlanIDs AS NVARCHAR(MAX) = null,
@PlanStartDate AS datetime,
@PlanEndDate AS datetime,
@CreatedStartDate AS datetime,
@CreatedEndDate AS datetime,
@CompletedStartDate AS datetime,
@CompletedEndDate AS datetime,
@ShowCompleted AS bit
)
AS
/***************************************************************************
Created by        :     Harsh Mehta
Created date      :     2022/06/10
Last modified by  :     
Last modified     :     
Comments		  :		
***************************************************************************/
BEGIN
if @Length = -1 Set @Length = 9223372036854775807 

Declare @Count int=0

Declare @PlanIDList Table
(
  PlanID int
)

IF(ISNULL(@Loader,'') != '')
BEGIN
	insert into @PlanIDList
	select td.PlanID from TripLoaders tl join LoadPlanTrips td on tl.TripID = td.TripID where CharIndex(',' + convert(varchar,tl.LoaderID) +',' ,  ',' + @Loader + ',') > 0
END

IF(ISNULL(@Driver,'') != '')
BEGIN
	insert into @PlanIDList
	select lpt.PlanID from TripDrivers td join LoadPlanTrips lpt on td.TripID = td.TripID where CharIndex(',' + convert(varchar,td.DriverID) +',' ,  ',' + @Driver + ',') > 0
END

IF(ISNULL(@CrewMember,'') != '')
BEGIN
	insert into @PlanIDList
	select td.PlanID from TripCrewMembers tcm join LoadPlanTrips td on tcm.TripID = td.TripID where CharIndex(',' + convert(varchar,tcm.CrewMemberID) +',' ,  ',' + @CrewMember + ',') > 0
END

IF(ISNULL(@Route,'') != '')
BEGIN
	insert into @PlanIDList
	select PlanID from LoadPlanTrips where CharIndex(',' + convert(varchar,RouteID) +',' ,  ',' + @Route + ',') > 0
END

IF(ISNULL(@Vehicle,'') != '')
BEGIN
	insert into @PlanIDList
	select lpt.PlanID from FleetDetails fd join LoadPlanTrips lpt on fd.fleetID = lpt.VehicleID where fd.FullDescription LIKE '%'+@Vehicle+'%' OR fd.VehicleModel LIKE '%'+@Vehicle+'%'
END


Declare @List Table
(
PlanID int,
[RowCount] int,
PlanNo  varchar(5000),
PlanDate  datetime,
Division  varchar(5000),
ManagerName varchar(5000),
ManagerPic varchar(5000),
TypeID int,
TypeName varchar(5000),
TypeColor varchar(5000),
StatusID int,
StatusName varchar(2000),
DriverWithImage nvarchar(max),
CrewMemberWithImage nvarchar(max),
Vehicle nvarchar(max),
DateCreated datetime,
DateCompleted datetime
)


insert into @List
select 
pd.PlanID,
0,
pd.PlanNo,
pd.PlanDate,
d.Value,
u.FirstName + ' ' + u.Surname,
stf.StaffPicture,
pd.TypeID,
t.Value,
ISNULL(t.Colour,'#000000'),
pd.StatusID,
s.Value,
DriverWithImage = JSON_VALUE(
				  REPLACE(
				  (Select _ = s.Firstname +' '+ s.Surname +'~'+ ISNULL(s.StaffPicture,'') From TripDrivers TD 
				  left join LoadPlanTrips LPT ON TD.TripID = LPT.TripID 
				  Left Join Users uu on TD.DriverID = uu.UserID 
				  left join Staff S ON uu.StaffID = S.StaffID 
				  Where LPT.PlanID = pd.PlanID FOR JSON PATH)
				  ,'"},{"_":"',', '),'$[0]._'),
CrewMemberWithImage = JSON_VALUE(
				  REPLACE(
				  (Select _ = s.Firstname +' '+ s.Surname +'~'+ ISNULL(s.StaffPicture,'') From TripCrewMembers TCM 
				  left join LoadPlanTrips LPT ON TCM.TripID = LPT.TripID 
				  Left Join Users uu on TCM.CrewMemberID = uu.UserID 
				  left join Staff S ON uu.StaffID = S.StaffID 
				  Where LPT.PlanID = pd.PlanID FOR JSON PATH)
				  ,'"},{"_":"',', '),'$[0]._'),
Vehicle = JSON_VALUE(
				  REPLACE(
				  (Select _ = FD.FullDescription From FleetDetails FD 
				  left join LoadPlanTrips LPT ON FD.fleetID = LPT.VehicleID
				  Where LPT.PlanID = pd.PlanID FOR JSON PATH)
				  ,'"},{"_":"',', '),'$[0]._'),
pd.DateCreated,
pd.DateCompleted
from LoadPlanDetails pd
left join Users u on pd.ManagerID = u.UserID
LEFT join Staff stf on u.StaffID = stf.StaffID
left join Lookup t on pd.TypeID = t.LookupID
left join Lookup s on pd.StatusID = s.LookupID
left join Lookup d on pd.DivisionID = d.LookupID
where 
(@PlanDescription IS NULL OR pd.PlanDescription LIKE '%'+@PlanDescription+'%') AND
(@PlanNo IS NULL OR pd.PlanNo LIKE '%'+@PlanNo+'%') AND
(@Vehicle IS NULL OR pd.PlanID IN (select PlanID from @PlanIDList)) AND
(@Division IS NULL OR CharIndex(',' + convert(varchar,pd.DivisionID) +',' ,  ',' + @Division + ',') > 0) AND
(@Loader IS NULL OR pd.PlanID IN (select PlanID from @PlanIDList)) AND
(@Driver IS NULL OR pd.PlanID IN (select PlanID from @PlanIDList)) AND
(@CrewMember IS NULL OR pd.PlanID IN (select PlanID from @PlanIDList)) AND
(@Type IS NULL OR CharIndex(',' + convert(varchar,pd.TypeID) +',' ,  ',' + @Type + ',') > 0) AND
(@Status IS NULL OR CharIndex(',' + convert(varchar,pd.StatusID) +',' ,  ',' + @Status + ',') > 0) AND
(@Manager IS NULL OR CharIndex(',' + convert(varchar,pd.ManagerID) +',' ,  ',' + @Manager + ',') > 0) AND
(@Route IS NULL OR pd.PlanID IN (select PlanID from @PlanIDList)) AND
(@PlanIDs IS NULL OR CharIndex(',' + convert(varchar,pd.PlanID) +',' ,  ',' + @PlanIDs + ',') > 0) AND
((@PlanStartDate IS NULL AND @PlanEndDate IS NULL) OR (CAST(pd.PlanDate as date) >= CAST(@PlanStartDate as date) AND CAST(pd.PlanDate as date) <= CAST(@PlanEndDate as date))) AND
((@CreatedStartDate IS NULL AND @CreatedEndDate IS NULL) OR (CAST(pd.DateCreated as date) >= CAST(@CreatedStartDate as date) AND CAST(pd.DateCreated as date) <= CAST(@CreatedEndDate as date))) AND
((@CompletedStartDate IS NULL AND @CompletedEndDate IS NULL) OR (CAST(pd.DateCompleted as date) >= CAST(@CompletedStartDate as date) AND CAST(pd.DateCompleted as date) <= CAST(@CompletedEndDate as date)))

set @Count = (select COUNT(PlanID) from @List)

update @List
set [RowCount] = @Count

SELECT * from @List B
ORDER BY
CASE WHEN @SortOrder = 'asc' AND @SortBy = 0 THEN B.PlanID END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 0 THEN B.PlanID END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 1 THEN B.PlanNo END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 1 THEN B.PlanNo END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 2 THEN B.PlanDate END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 2 THEN B.PlanDate END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 3 THEN B.Division END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 3 THEN B.Division END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 4 THEN B.ManagerName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 4 THEN B.ManagerName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 5 THEN B.TypeName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 5 THEN B.TypeName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 6 THEN B.StatusName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 6 THEN B.StatusName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 7 THEN B.DriverWithImage END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 7 THEN B.DriverWithImage END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 8 THEN B.CrewMemberWithImage END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 8 THEN B.CrewMemberWithImage END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 9 THEN B.Vehicle END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 9 THEN B.Vehicle END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 10 THEN B.DateCreated END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 10 THEN B.DateCreated END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 11 THEN B.DateCompleted END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 11 THEN B.DateCompleted END desc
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
where UserID=@UserID and ClassType='LoadingPlanStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='LoadingPlanStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0
END

select SL.StatusID,
UPPER(SL.Status) as Status,
(Case WHEN SL.StatusID=0 THEN ISNULL(SL.Count,0) ELSE ISNULL(SLCOUNT.Count,0) END) as Count,
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from 
(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class='LoadingPlanStatus'
union select 0 as StatusID,@Count as Count, 'TOTAL' as Status,@Count as Value) SL
JOIN @StatusViewColumn SVC
ON SL.StatusID = SVC.StatusID
lEFT JOIN 
(select COUNT(PlanID) as Count,StatusID from @List 
Group by StatusID)as SLCOUNT
ON SL.StatusID=SLCOUNT.StatusID
order by SVC.Position
END
GO