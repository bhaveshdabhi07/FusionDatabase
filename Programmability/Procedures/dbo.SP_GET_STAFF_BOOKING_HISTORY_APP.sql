SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_STAFF_BOOKING_HISTORY_APP]
(
@UserID int,
@JobRole varchar(500) = null,
@Status int = null,
@FromDate datetime = null,
@ToDate datetime = null
)
AS
select DISTINCT
ss.Firstname + ' ' + ss.Surname as StaffName,
ss.StaffPicture,
st.Value as ShiftType,
l.Value as JobRole,
sbd.Date,
sbd.StartTime,
sbd.EndTime,
s.Value as Status,
ISNULL(s.Colour,'#000000') as StatusColor,
sbd.Notes,
rr.Value as ReplaceReason,
stf.Firstname + ' ' + stf.Surname as ReplaceToName
from StaffBookingDate sbd
join Staff ss on sbd.StaffID = ss.StaffID
join Users u on sbd.StaffID = u.StaffID
join StaffCalendar sc on sbd.StaffCalendarID = sc.StaffCalendarID
left join Lookup l on sc.JobRoleID = l.LookupID
left join Lookup s on sbd.StatusID = s.LookupID
left join Lookup rr on sbd.ReplaceReasonID = rr.LookupID
left join Lookup st on sbd.ShiftTypeID = st.LookupID
left join Staff stf on sbd.ReplaceTo = stf.StaffID
where u.UserID = @UserID
AND (@JobRole IS NULL OR l.Value LIKE '%'+ @JobRole +'%')
AND (@Status IS NULL OR sbd.StatusID = @Status)
AND (@FromDate IS NULL OR CAST(sbd.Date as date) >= CAST(@FromDate as date))
AND (@ToDate IS NULL OR CAST(sbd.Date as date) <= CAST(@ToDate as date))
GO