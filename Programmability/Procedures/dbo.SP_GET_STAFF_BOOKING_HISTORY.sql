SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_STAFF_BOOKING_HISTORY]
(
@Start AS BIGINT,
@Length AS BIGINT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@StaffID int,
@EntityID int
)
AS
select 
l.Value as Role,
sbd.Date,
sbd.StartTime,
sbd.EndTime,
s.Value as Status,
ISNULL(s.Colour,'#000000') as StatusColor,
rr.Value as ReplaceReason,
stf.Firstname + ' ' + stf.Surname as ReplaceToName
into #BookingHistory
from StaffBookingDate sbd
join StaffCalendar sc on sbd.StaffCalendarID = sc.StaffCalendarID
left join Lookup l on sc.JobRoleID = l.LookupID
left join Lookup s on sbd.StatusID = s.LookupID
left join Lookup rr on sbd.ReplaceReasonID = rr.LookupID
left join Staff stf on sbd.ReplaceTo = stf.StaffID
where sbd.StaffID = @StaffID AND sc.EntityID = @EntityID
AND CAST(sc.StartDate as date) > dateadd(month, -3,  cast(getdate() as date)) AND CAST(sc.StartDate as date) <= CAST(GETDATE() as date)
group by l.Value,sbd.Date,sbd.StartTime,sbd.EndTime,s.Value,stf.Firstname,stf.Surname,rr.Value,ISNULL(s.Colour,'#000000')

select* from #BookingHistory 
order by Date DESC
OFFSET     @Start ROWS  
FETCH NEXT @Length ROWS ONLY

select COUNT(*) from #BookingHistory
GO