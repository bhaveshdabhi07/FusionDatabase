SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_GET_AVAILABLE_BOOKINGS_FOR_STAFF]
(
@UserID int,
@JobRole varchar(500) = null,
@Status int = null,
@FromDate datetime = null,
@ToDate datetime = null
)
AS

DECLARE @UserLevelID int = (select UserlevelID from Users where UserID = @UserID)

DECLARE @AvailStatus varchar(1000) = (select SettingValue from SystemSetting where SettingName = 'STATUSES_IF_BOOKINGS_ARE_AVAILABLE')

select DISTINCT
sc.StaffCalendarID,
e.Company,
ec.FirstName + ' ' + ec.Surname as ContactName,
st.Value as ShiftType,
l.Value as JobRole,
sc.StartDate,
sc.EndDate,
sc.StartTime,
sc.EndTime,
CASE WHEN datediff(HOUR,Starttime,Endtime)<0 THEN 24+datediff(HOUR,Starttime,Endtime) 
      ELSE datediff(HOUR,Starttime,Endtime) END TotalHours,
bs.Value as BookingStatus,
sc.StaffCalendarStatusID as BookingStatusID,
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = sc.StaffCalendarStatusID AND isListStatus = 1 AND ClassType = 'BookingStatus'),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLevelID AND StatusID = sc.StaffCalendarStatusID AND isListStatus = 1 AND ClassType = 'BookingStatus'),'#000000')) as BookingStatusColor
from StaffCalendar sc
left join Entity e on sc.EntityID = e.EntityID
left join EntityContact ec on sc.EntityContactID = ec.EntityContactID
left join Lookup l on sc.JobRoleID = l.LookupID
left join Lookup st on sc.ShiftTypeID = st.LookupID
left join Lookup bs on sc.StaffCalendarStatusID = bs.LookupID
where (@JobRole IS NULL OR l.Value LIKE '%'+ @JobRole +'%')
AND (@Status IS NULL OR sc.StaffCalendarStatusID = @Status)
AND ((@FromDate IS NULL AND @ToDate IS NULL) OR (CAST(sc.StartDate as date) >= CAST(@FromDate as date) AND CAST(sc.StartDate as date) <= CAST(@ToDate as date))
OR (CAST(sc.EndDate as date) >= CAST(@FromDate as date) AND CAST(sc.EndDate as date) <= CAST(@ToDate as date)))
AND (CharIndex(',' + convert(varchar,sc.StaffCalendarStatusID) +',' ,  ',' + @AvailStatus + ',') > 0)
GO