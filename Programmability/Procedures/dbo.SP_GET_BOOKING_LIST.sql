SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_GET_BOOKING_LIST]
(
@Start BIGINT = null,
@Length BIGINT = null,
@SortBy AS INT = null,
@SortOrder AS NVARCHAR(10) = null,
@RoleID AS INT,
@UserID AS INT,
@TextSearch AS VARCHAR(500) = null,
@BookingID AS NVARCHAR(MAX) = null,
@BoardList AS NVARCHAR(MAX) = null,
@DestinationList AS NVARCHAR(MAX) = null,
@CarrierList AS NVARCHAR(MAX) = null,
@NationalityList AS NVARCHAR(MAX) = null,
@Infant AS bit = null,
@StartDate AS DATETIME = null,
@EndDate As DATETIME = null
)
AS
/***************************************************************************
Created by        :     Bhavesh Dabhi 
Created date      :     2019/12/10
Last modified by  :     Bhavesh Dabhi
Last modified     :     2020/07/22
Comments		  :		Resolved the date issue
***************************************************************************/
BEGIN
if @Length = -1 Set @Length = 9223372036854775807 

Declare @Count int=0
Declare @Total int=0

Declare @BookingIDs Table
(
  BookingID int
)

if(@TextSearch is not null and @TextSearch != '')
Begin
		Insert into @BookingIDs
		select BookingID from TripPassengers tp where 
		(tp.CellNr LIKE '%'+@TextSearch+'%' OR tp.Surname LIKE '%'+@TextSearch+'%')
End

if(@NationalityList is not null and @NationalityList != '')
Begin
		Insert into @BookingIDs
		select BookingID from TripPassengers tp where 
		(CharIndex(',' + convert(varchar,tp.Nationality) +',' ,  ',' + @NationalityList + ',') > 0)
End

if(@Infant is not null and @Infant != '')
Begin
		Insert into @BookingIDs
		select BookingID from TripPassengers tp where 
		(ISNULL(tp.Infant,0) = @Infant)
End

Declare @bookList Table
(
BookingID int,
[RowCount] int,
TripName varchar(5000),
Board int,
BoardName varchar(5000),
Destination int,
DestinationName varchar(5000),
[Date] Datetime,
Total decimal(18,2),
NoOfPassengers int
)

insert into @bookList(BookingID,[RowCount],TripName,Board,BoardName,Destination,DestinationName,[Date],Total,
NoOfPassengers)
select 
tb.BookingID,
0,
td.TripName,
td.Board,
b.Value as BoardName,
td.Destination,
d.Value as DestinationName,
tb.Date,
(tb.NoOfSeats * td.CostPerSeat) as Total,
ISNULL(tb.NoOfSeats,0) as NoOfSeats
from TripBookings tb
join TripDetails td on tb.TripID = td.TripID
left join Lookup b on td.Board = b.LookupID
left join Lookup d on td.Destination = d.LookupID
where 
(@TextSearch IS NULL OR td.TripName LIKE '%'+@TextSearch+'%' OR Cast(tb.BookingID as varchar(50)) LIKE '%'+@TextSearch+'%'
 OR Cast(tb.BookingID as varchar(50)) LIKE '%'+@TextSearch+'%') AND
(@TextSearch IS NULL OR tb.BookingID IN (select BookingID from @BookingIDs)) AND
(@Infant IS NULL OR tb.BookingID IN (select BookingID from @BookingIDs)) AND
(@NationalityList IS NULL OR tb.BookingID IN (select BookingID from @BookingIDs)) AND
(@BookingID IS NULL OR CharIndex(',' + convert(varchar,tb.BookingID) +',' ,  ',' + @BookingID + ',') > 0) AND
(@BoardList IS NULL OR CharIndex(',' + convert(varchar,td.Board) +',' ,  ',' + @BoardList + ',') > 0) AND
(@DestinationList IS NULL OR CharIndex(',' + convert(varchar,td.Destination) +',' ,  ',' + @DestinationList + ',') > 0)
--(@CarrierList IS NULL OR CharIndex(',' + convert(varchar,td.Carrier) +',' ,  ',' + @CarrierList + ',') > 0)

set @Count = (select COUNT(BookingID) from @bookList)

update @bookList
set [RowCount] = @Count


SELECT * from @bookList B
ORDER BY
CASE WHEN @SortOrder = 'asc' AND @SortBy = 0 THEN B.BookingID END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 0 THEN B.BookingID END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 1 THEN B.BookingID END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 1 THEN B.BookingID END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 2 THEN B.TripName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 2 THEN B.TripName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 3 THEN B.BoardName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 3 THEN B.BoardName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 4 THEN B.DestinationName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 4 THEN B.DestinationName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 5 THEN B.[Date] END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 5 THEN B.[Date] END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 6 THEN B.NoOfPassengers END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 6 THEN B.NoOfPassengers END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 7 THEN B.Total END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 7 THEN B.Total END desc,
CASE WHEN @SortOrder is null AND @SortBy = 0 THEN B.BookingID END desc
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

select COUNT(*) from (select DISTINCT Board from @bookList)blist

select COUNT(*) from (select DISTINCT Destination from @bookList)dlist

select ISNULL(SUM(NoOfPassengers),0) from @bookList

select DISTINCT COUNT(tp.PassengerID) from @bookList bl
join TripPassengers tp on bl.BookingID = tp.BookingID
where ISNULL(tp.Infant,0) = 1

select ISNULL(SUM(Total),0) from @bookList

END
GO