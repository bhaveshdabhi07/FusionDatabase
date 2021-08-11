SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_GET_BOOKING_ROUTE_LIST]
(
@Start BIGINT = null,
@Length BIGINT = null,
@SortBy AS INT = null,
@SortOrder AS NVARCHAR(10) = null,
@Board AS INT = null,
@Destination AS INT = null,
@StartDate AS DATETIME = null,
@EndDate AS DATETIME = null,
@Discount AS INT = null,
@Currency AS INT = null,
@Carrier AS INT = null,
@NoOfSeats AS INT = null
)
AS
/***************************************************************************
Created by        :     Bhavesh Dabhi 
Created date      :     2019/12/04
Last modified by  :     Bhavesh	Dabhi
Last modified     :     2019/12/10
Comments		  :		added filter for get the available seats
***************************************************************************/
BEGIN
if @Length = -1 Set @Length = 9223372036854775807 

Declare @Count int=0

Declare @BookingRouteList Table
(
TripID int,
[RowCount] int,
TripName varchar(5000),
StatusID int,
StatusName varchar(5000),
BoardName varchar(5000),
DestinationName varchar(5000),
BoardDate datetime,
ArrivalDate datetime,
Carrier varchar(5000),
[Service] varchar(5000),
Class varchar(5000),
AvailableSeats int,
Season varchar(5000),
Fare decimal(18,2)
)

;WITH cte_Recursion AS
(
  SELECT @StartDate AS [Date]
  UNION ALL
  SELECT DATEADD(DAY, 1, [Date])
  FROM cte_Recursion
  WHERE [Date] < @EndDate
)

insert into @BookingRouteList(TripID,[RowCount],TripName,StatusID,StatusName,BoardName,DestinationName,
BoardDate,ArrivalDate,Carrier,[Service],Class,AvailableSeats,Season,Fare)
select 
td.TripID,
0,
td.TripName,
td.StatusID,
l.Value as StatusName,
b.Value as BoardName,
d.Value as DestinationName,
cte.Date + CAST(td.EstimatedDepartureTime AS DATETIME) as BoardDate,
cte.Date + CAST(td.EstimatedDepartureTime AS DATETIME) as ArrivalDate,
'' as Carrier,
'' as [Service],
'' as Class,
td.NoOfSeats - (select ISNULL(SUM(tb.NoOfSeats),0) from TripBookings tb where CAST(tb.Date as DATE) = CAST(cte.Date as DATE)
AND tb.TripID = td.TripID) as AvailableSeats,
'' as Season,
td.CostPerSeat as Fare
from TripDetails td
join Users u on td.AddedBy = u.UserID
join cte_Recursion cte on td.[Day] = DATENAME(weekday, cte.[Date])
left join Lookup l on td.StatusID = l.LookupID
left join Lookup b on td.Board = b.LookupID
left join Lookup d on td.Destination = d.LookupID
where 
(td.Board = @Board) AND
(td.Destination = @Destination)
--(@Discount IS NULL OR td.Board = @Discount) AND
--(@Currency IS NULL OR td.Board = @Currency) AND
--(@Carrier IS NULL OR td.Board = @Carrier) 
AND (@NoOfSeats IS NULL OR (td.NoOfSeats - (select ISNULL(SUM(tb.NoOfSeats),0) from TripBookings tb where CAST(tb.Date as DATE) = CAST(cte.Date as DATE)
AND tb.TripID = td.TripID)) >= @NoOfSeats)

set @Count = (select COUNT(TripID) from @BookingRouteList)
update @BookingRouteList
set [RowCount] = @Count


SELECT * from @BookingRouteList B
ORDER BY
CASE WHEN @SortOrder = 'asc' AND @SortBy = 0 THEN B.TripID END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 0 THEN B.TripID END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 1 THEN B.TripName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 1 THEN B.TripName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 2 THEN B.StatusName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 2 THEN B.StatusName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 3 THEN B.BoardName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 3 THEN B.BoardName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 4 THEN B.DestinationName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 4 THEN B.DestinationName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 5 THEN B.BoardDate END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 5 THEN B.BoardDate END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 6 THEN B.ArrivalDate END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 6 THEN B.ArrivalDate END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 7 THEN B.Carrier END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 7 THEN B.Carrier END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 8 THEN B.[Service] END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 8 THEN B.[Service] END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 9 THEN B.Class END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 9 THEN B.Class END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 10 THEN B.AvailableSeats END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 10 THEN B.AvailableSeats END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 11 THEN B.Season END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 12 THEN B.Season END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 13 THEN B.Fare END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 13 THEN B.Fare END desc,
CASE WHEN @SortOrder is null AND @SortBy = 0 THEN B.BoardDate END
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
END
GO