SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO





CREATE VIEW [dbo].[V_GET_SHIFT_STAFF]
AS
	select 
	sss.ShiftID,
	sss.ShiftStaffID,
	sss.StaffID,
	(s.Firstname + ' ' + s.Surname) as StaffName,
	sss.StartDate,
	sss.EndDate,
	sss.TaskID,
	ISNULL(l.Value,'') as TaskName,
	ISNULL(sss.TotalHours,0) as TotalHours,
	CAST(ISNULL((select SUM(DATEDIFF(hour, CAST('18:00' as time),CAST(ss.EndDate as time))) from Shift_Staff ss where ss.ShiftID = sp.ShiftID and ss.StaffID = sss.StaffID and CAST(ss.EndDate as Time) > CAST('18:00' as time)),0) as FLOAT) as NightShift,
	CAST(ISNULL((DATEDIFF(hour,CAST(sp.StartDate as TIME),CAST(sp.EndDate as TIME)) - ISNULL(st.BreakTime,0)),0) as FLOAT) as HoursReq,
	ISNULL((select SUM(TotalHours) from Shift_Staff ss where ss.ShiftID = sp.ShiftID and ss.StaffID = sss.StaffID and DATENAME(WEEKDAY,sp.StartDate) = 'Saturday'),0) as SaturdayHours,
	ISNULL((select SUM(TotalHours) from Shift_Staff ss where ss.ShiftID = sp.ShiftID and ss.StaffID = sss.StaffID and DATENAME(WEEKDAY,sp.StartDate) = 'Sunday'),0) as SundayHours,
	ISNULL((select SUM(TotalHours) from Shift_Staff ss where ss.ShiftID = sp.ShiftID and ss.StaffID = sss.StaffID and CAST(sp.StartDate as Date) IN (select Date from PublicHoliday where isnull(thisYear,0) = 1 AND isnull(IsWorkDay,0) = 0)),0) as PublicHolidayHours,
	[dbo].[fn_GetShiftOvertime](sp.ShiftID,sp.StartDate,sp.EndDate,st.BreakTime,sss.StaffID) as OverTime
	from Shift_Staff sss
	join Shift_Planner_Details sp on sss.ShiftID = sp.ShiftID
	left join ShiftType st on sp.ShiftType = st.ShiftTypeID
	join Staff s on sss.StaffID = s.StaffID
	left join Lookup l on sss.TaskID = l.LookupID

GO