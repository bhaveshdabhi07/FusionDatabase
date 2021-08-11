SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_GET_BOOKING_BY_ID]
@BookingID int
AS

;WITH lookuptable as
(
	select LookupID, Value from Lookup
)

select 
tb.BookingID,
td.TripName,
b.Value as Board,
d.Value as Destination,
tb.Date,
(tb.NoOfSeats * td.CostPerSeat) as Total,
tb.NoOfSeats,
tp.CellNr,
tp.Initials,
tp.IDNumber,
tp.Infant,
tp.SeatNo,
tp.Surname,
t.Value as Title,
n.Value as Nationality,
p.Value as PassportType
from TripBookings tb
join TripDetails td on tb.TripID = td.TripID
join TripPassengers tp on tb.BookingID = tp.BookingID
left join lookuptable b on td.Board = b.LookupID
left join lookuptable d on td.Destination = d.LookupID
left join lookuptable n on tp.Nationality = n.LookupID
left join lookuptable t on tp.Title = t.LookupID
left join lookuptable p on tp.PassType = p.LookupID
where tb.BookingID = @BookingID
GO