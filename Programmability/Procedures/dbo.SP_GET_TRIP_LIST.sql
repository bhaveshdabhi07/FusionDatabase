SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_GET_TRIP_LIST]
(
@Start BIGINT = null,
@Length BIGINT = null,
@SortBy AS INT = null,
@SortOrder AS NVARCHAR(10) = null,
@RoleID AS INT,
@UserID AS INT,
@TripName AS VARCHAR(500) = null,
@BusList AS NVARCHAR(MAX) = null,
@BoardList AS NVARCHAR(MAX) = null,
@DestinationList AS NVARCHAR(MAX) = null,
@DayList AS NVARCHAR(MAX) = null,
@RecurrenceList AS NVARCHAR(MAX) = null,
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
Declare @Total int=0

Declare @TripList Table
(
TripID int,
[RowCount] int,
TripName varchar(5000),
BusName varchar(5000),
BusNo varchar(5000),
BusRegistrationNo varchar(5000),
BoardName varchar(5000),
DestinationName varchar(5000),
Recurrence varchar(5000),
EstimatedDepartureTime time(7),
EstimatedDurationOfTrip varchar(5000),
SeatAllocation int,
CostPerSeat decimal(18,2),
NoOfSeats int,
Notes nvarchar(max),
AddedBy varchar(5000),
DateAdded datetime,
[Day] varchar(5000),
StatusID int,
StatusName varchar(5000)
)

insert into @TripList(TripID,[RowCount],TripName,BusName,BusNo,BusRegistrationNo,BoardName,DestinationName,Recurrence,
EstimatedDepartureTime,EstimatedDurationOfTrip,SeatAllocation,CostPerSeat,NoOfSeats,Notes,AddedBy,DateAdded,[Day],StatusID,StatusName)
select 
td.TripID,
0,
td.TripName,
bd.BusName,
bd.BusNo,
bd.RegistrationNo as BusRegistrationNo,
b.Value as BoardName,
d.Value as DestinationName,
td.Recurrence,
td.EstimatedDepartureTime,
td.EstimatedDurationOfTrip,
td.SeatAllocation,
td.CostPerSeat,
td.NoOfSeats,
td.Notes,
u.FirstName +' '+u.Surname as AddedBy,
td.DateAdded,
td.[Day],
td.StatusID,
l.Value as StatusName
from TripDetails td
join BusDetails bd on td.BusID = bd.BusID
join Users u on td.AddedBy = u.UserID
left join Lookup l on td.StatusID = l.LookupID
left join Lookup b on td.Board = b.LookupID
left join Lookup d on td.Destination = d.LookupID
where 
(@TripName IS NULL OR td.TripName LIKE '%'+@TripName+'%') AND
(@BusList IS NULL OR CharIndex(',' + convert(varchar,td.BusID) +',' ,  ',' + @BusList + ',') > 0) AND
(@BoardList IS NULL OR CharIndex(',' + convert(varchar,td.Board) +',' ,  ',' + @BoardList + ',') > 0) AND
(@DestinationList IS NULL OR CharIndex(',' + convert(varchar,td.Destination) +',' ,  ',' + @DestinationList + ',') > 0) AND
(@DayList IS NULL OR CharIndex(',' + convert(varchar,td.[Day]) +',' ,  ',' + @DayList + ',') > 0) AND
(@RecurrenceList IS NULL OR CharIndex(',' + convert(varchar,td.Recurrence) +',' ,  ',' + @RecurrenceList + ',') > 0) AND
(@StatusList IS NULL OR CharIndex(',' + convert(varchar,td.StatusID) +',' ,  ',' + @StatusList + ',') > 0)

set @Count = (select COUNT(TripID) from @TripList)

set @Total = (select SUM(ISNULL(NoOfSeats,0)) from @TripList)

update @TripList
set [RowCount] = @Count


SELECT * from @TripList B
ORDER BY
CASE WHEN @SortOrder = 'asc' AND @SortBy = 0 THEN B.TripID END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 0 THEN B.TripID END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 1 THEN B.TripName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 1 THEN B.TripName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 2 THEN B.BoardName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 2 THEN B.BoardName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 3 THEN B.DestinationName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 3 THEN B.DestinationName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 4 THEN B.BusName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 4 THEN B.BusName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 5 THEN B.BusNo END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 5 THEN B.BusNo END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 6 THEN B.BusRegistrationNo END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 6 THEN B.BusRegistrationNo END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 7 THEN B.NoOfSeats END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 7 THEN B.NoOfSeats END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 8 THEN B.[Day] END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 8 THEN B.[Day] END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 9 THEN B.Recurrence END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 9 THEN B.Recurrence END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 10 THEN B.EstimatedDepartureTime END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 10 THEN B.EstimatedDepartureTime END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 11 THEN B.EstimatedDurationOfTrip END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 11 THEN B.EstimatedDurationOfTrip END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 12 THEN B.SeatAllocation END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 12 THEN B.SeatAllocation END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 13 THEN B.CostPerSeat END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 13 THEN B.CostPerSeat END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 14 THEN B.Notes END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 14 THEN B.Notes END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 15 THEN B.AddedBy END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 15 THEN B.AddedBy END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 16 THEN B.DateAdded END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 16 THEN B.DateAdded END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 17 THEN B.StatusName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 17 THEN B.StatusName END desc,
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
where UserID=@UserID and ClassType='TripStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='TripStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0
END

select SL.StatusID,
UPPER(SL.Status) as Status,
(Case WHEN SL.StatusID=0 THEN ISNULL(SL.Count,0) WHEN SL.StatusID=-1 THEN ISNULL(SL.Count,0) ELSE ISNULL(SLCOUNT.Count,0) END) as Count,
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from 
(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class='TripStatus'
union select 0 as StatusID,@Count as Count, 'TOTAL' as Status,0 as Value
union select -1 as StatusID,@Total as Count, 'TOTAL NO. OF SEATS' as Status, 0 as Value) SL
JOIN @StatusViewColumn SVC
ON SL.StatusID = SVC.StatusID
LEFT JOIN
(select COUNT(TripID) as Count,StatusID from @TripList 
Group by StatusID)as SLCOUNT
ON SL.StatusID=SLCOUNT.StatusID
order by SVC.Position

END
GO