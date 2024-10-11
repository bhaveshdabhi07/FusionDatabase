SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Get_Staff_Payroll_From_Booking]
(
@StartDate datetime = null,
@EndDate datetime = null,
@DivisionID varchar(8000) = null,
@CreatedBy varchar(8000) = null,
@Status varchar(8000) = null,
@ClientName varchar(500) = null,
@BookingIDs varchar(8000) = null,
@Assignee varchar(8000) = null,
@TimesheetCreatedStartDate datetime = null,
@TimesheetCreatedEndDate datetime = null
)
AS
--------------------------------------------  
--Created By		:   
--Created Date		:  
--Modified by		:  Bhavesh Dabhi  
--Modified Date		:  11/07/2024  
--Comments			:  Added Reference in the List
--------------------------------------------  
DECLARE @PostedStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'POSTED_STATUS_FOR_TIMESHEET_CREATE')
DECLARE @PayrollStaffStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'PAYROLL_STAFF_SHIFT_BOOKING_STATUS')
DECLARE @InvoiceStaffStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'INVOICE_STAFF_SHIFT_BOOKING_STATUS')
DECLARE @JournalStaffStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'JOURNALS_DEFAULT_SHIFT_STATUS')

Select 
	SB.StaffID,
	SB.Date,
	SB.StartTime,
	SB.EndTime,
	MAX(JRD.DivisionID) as DivisionID,
	SB.ShiftTypeID,
	SHT.Value as [ShiftType],
	Convert(decimal(18,2),ISNULL(SB.Payrate,0)) as [Payrate],
	Convert(decimal(18,2),ISNULL(SB.TotalHours,SB.Hours)) as Hours,
	T.TimesheetID,
	T.TimesheetDate,
	SU.UserID as TimesheetUserID,
	SC.EntityID,
	SC.ProjectID,
	SB.ModuleID,
	api.PayrollItemID,
	api.ItemCode,
	api.ItemDescription
From StaffBookingDate SB
Join StaffCalendar SC
ON SB.StaffCalendarID = SC.StaffCalendarID
JOIN Staff S
ON SB.StaffID = S.StaffID
JOIN Users SU
ON S.StaffID = SU.StaffID
Join Entity E
ON SC.EntityID = E.EntityID
Join Lookup SHT
ON SB.ShiftTypeID = SHT.LookupID
JOIN Timesheet T  
 ON T.TimesheetDate = CONVERT(DATETIME, CONVERT(CHAR(8), SB.Date, 112) + ' ' + CONVERT(CHAR(8), SB.StartTime, 108)) AND T.DeveloperID = SU.UserID   
 AND T.DocID = SC.StaffCalendarID AND T.ModuleID = SB.ModuleID AND T.ProjectID = SC.ProjectID AND T.EntityID = E.EntityID 
Left Join LookupDivision JRD 
on JRD.LookupID = SC.JobRoleID
LEFT JOIN AccPayrollItem api on SHT.Hierarchy = api.PayrollItemID
LEFT JOIN StaffCalendarAssignee SCAA on SCAA.StaffCalendarID = SC.StaffCalendarID

Where SC.StaffCalendarID IS NOT NULL
AND (@ClientName IS NULL OR E.Company LIKE '%'+@ClientName+'%')
AND (@CreatedBy is null OR CharIndex(',' + convert(varchar,SC.CreatedBy) +',' ,  ',' + @CreatedBy + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,JRD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@Status IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)
AND ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(SB.Date as date) >= CAST(@StartDate as date) AND CAST(SB.Date as date) <= CAST(@EndDate as date)))
AND (@BookingIDs IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarID) +',' ,  ',' + @BookingIDs + ',') > 0)
AND (@Assignee IS NULL OR CharIndex(',' + CAST(SCAA.StaffID as varchar) +',' ,  ',' + @Assignee + ',') > 0)
AND ((@TimesheetCreatedStartDate IS NULL AND @TimesheetCreatedEndDate IS NULL) OR (CAST(T.CapturedDate as date) >= CAST(@TimesheetCreatedStartDate as date) AND CAST(T.CapturedDate as date) <= CAST(@TimesheetCreatedEndDate as date)))
AND (SB.StatusID = @PostedStatus OR SB.StatusID = @PayrollStaffStatus OR SB.StatusID = @InvoiceStaffStatus OR SB.StatusID = @JournalStaffStatus)
group by 
SB.StaffID,
	SB.Date,
	SB.StartTime,
	SB.EndTime,
	SB.ShiftTypeID,
	SHT.Value,
	SB.Payrate,
	SB.TotalHours,
	SB.Hours,
	T.TimesheetID,
	T.TimesheetDate,
	SU.UserID,
	SC.EntityID,
	SC.ProjectID,
	SB.ModuleID,
	api.PayrollItemID,
	api.ItemCode,
	api.ItemDescription
GO