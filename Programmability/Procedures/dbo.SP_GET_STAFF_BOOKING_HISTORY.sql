SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_STAFF_BOOKING_HISTORY]
(
@StaffID int,
@EntityID int
)
AS
select 
l.Value as Role,
sc.StartDate,
sc.EndDate
from StaffBookingDate sbd
join StaffCalendar sc on sbd.StaffCalendarID = sc.StaffCalendarID
left join Lookup l on sc.JobRoleID = l.LookupID
where sbd.StaffID = @StaffID AND sc.EntityID = @EntityID
AND CAST(sc.StartDate as date) > dateadd(month, -6,  cast(getdate() as date)) AND CAST(sc.StartDate as date) <= CAST(GETDATE() as date)
group by l.Value,sc.StartDate,sc.EndDate
GO