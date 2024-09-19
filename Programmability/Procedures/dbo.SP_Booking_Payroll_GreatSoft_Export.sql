SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Booking_Payroll_GreatSoft_Export]
(
	@StartDate datetime = null,
	@EndDate datetime = null,
	@BookingIDs nvarchar(max) = null,
@TimesheetCreatedStartDate datetime = null,
@TimesheetCreatedEndDate datetime = null
)
AS

--------------------------------------------  
--Created By		:   
--Created Date		:  
--Modified by		:  Bhavesh Dabhi  
--Modified Date		:  19/09/2024  
--Comments			:  Changed to load the rate from RateAmount table to StaffBookingDate table
--------------------------------------------  

DECLARE @PostedStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'POSTED_STATUS_FOR_TIMESHEET_CREATE')

Select 
	A.StaffNum,
	A.EDCode,
	Convert(decimal(18,2),SUM(A.[Amount])) AS [Amount]
From (
	Select
		S.StaffNum,
		AP.ItemCode as EDCode,
		SUM(T.HoursDone) * SBD.Payrate as [Amount]
	From StaffBookingDate SBD
	JOIN StaffCalendar SC
	ON SBD.StaffCalendarID = SC.StaffCalendarID
	JOIN Staff S
	ON SBD.StaffID = S.StaffID
	JOIN Users U
	ON S.StaffID = U.StaffID
	join Entity E
	ON SC.EntityID = E.EntityID
	join Projects P
	ON E.EntityID = P.EntityID AND P.ProjectName = E.Company + CONVERT(varchar,SC.StartDate,112)
	Join Lookup ST
	ON SBD.ShiftTypeID = ST.LookupID
	join Lookup jr
	ON SC.JobRoleID = jr.LookupID
	Join Modules M
	ON M.ProjectID = P.ProjectID AND M.ModuleName = jr.Value + ' - ' + ST.Value
	JOIN Timesheet T
	ON T.TimesheetDate = CONVERT(DATETIME, CONVERT(CHAR(8), SBD.Date, 112) + ' ' + CONVERT(CHAR(8), SBD.StartTime, 108)) AND T.DeveloperID = U.UserID 
	AND T.DocID = SC.StaffCalendarID AND T.ModuleID = M.ModuleID AND T.ProjectID = P.ProjectID AND T.EntityID = E.EntityID
	left join Users cb
	ON sc.CreatedBy = cb.UserID
	Left Join AccPayrollItem AP
	ON M.PayrollItemID = AP.PayrollItemID
	Where ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(TimesheetDate as date) >= CAST(@StartDate as date) AND CAST(TimesheetDate as date) <= CAST(@EndDate as date)))
	AND S.StaffNum IS NOT NULL
	AND (@BookingIDs IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarID) +',' ,  ',' + @BookingIDs + ',') > 0)
	AND ((@TimesheetCreatedStartDate IS NULL AND @TimesheetCreatedEndDate IS NULL) OR (CAST(T.CapturedDate as date) >= CAST(@TimesheetCreatedStartDate as date) AND CAST(T.CapturedDate as date) <= CAST(@TimesheetCreatedEndDate as date)))
	AND SBD.StatusID = @PostedStatus
	Group By S.StaffNum,AP.ItemCode, SBD.Payrate) A
Group By A.StaffNum,	A.[EDCode]
GO