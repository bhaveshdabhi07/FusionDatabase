SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Update_Staff_Booking_Payroll_Data]
(
@StartDate datetime,
@EndDate datetime,
@DivisionID nvarchar(max) = null,
@CreatedBy nvarchar(max) = null,
@Status nvarchar(max) = null,
@ClientName varchar(500) = null,
@BookingIDs nvarchar(max) = null,
@UserID int
)
AS

Declare @JobRoleIDs Table    
(    
  JobRoleID int    
)  

IF(@DivisionID IS NOT NULL)
BEGIN
	insert into @JobRoleIDs
	select JRD.LinkedTo from SubLinkLookup JRD
	where JRD.Class = 'StaffJobRoleDivisions' AND CharIndex(',' + JRD.Value +',' ,  ',' + @DivisionID + ',') > 0

END

DECLARE @PayrollStaffStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'PAYROLL_STAFF_SHIFT_BOOKING_STATUS')
DECLARE @PayrollStaffBookingStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'PAYROLL_STAFF_BOOKING_STATUS')
DECLARE @PostedStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'POSTED_STATUS_FOR_TIMESHEET_CREATE')

IF(ISNULL(@PayrollStaffStatus,'') != '')
BEGIN
update SB
set StatusID = @PayrollStaffStatus,
DateExported = GETDATE(),
ExportedBy = @UserID
From StaffBookingDate SB
Left Join StaffCalendar SC
ON SB.StaffCalendarID = SC.StaffCalendarID
Left Join Entity E
ON SC.EntityID = E.EntityID
Where SC.StaffCalendarID IS NOT NULL
AND (@ClientName IS NULL OR E.Company LIKE '%'+E.Company+'%')
AND (@CreatedBy is null OR CharIndex(',' + convert(varchar,SC.CreatedBy) +',' ,  ',' + @CreatedBy + ',') > 0)
AND (@DivisionID is null OR SC.JobRoleID IN (select JobRoleID from @JobRoleIDs))
AND (@Status IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)
AND ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(SB.Date as date) >= CAST(@StartDate as date) AND CAST(SB.Date as date) <= CAST(@EndDate as date)))
AND (@BookingIDs IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarID) +',' ,  ',' + @BookingIDs + ',') > 0)
AND (SB.StatusID = @PostedStatus)
END

IF(@BookingIDs IS NOT NULL)
BEGIN
	DECLARE @bookingid int
	DECLARE booking_cursor CURSOR FOR
	SELECT StaffCalendarID from StaffCalendar where CharIndex(',' + convert(varchar,StaffCalendarID) +',' ,  ',' + @BookingIDs + ',') > 0
	
	OPEN booking_cursor
	
	FETCH NEXT FROM booking_cursor INTO @bookingid
	
	WHILE @@FETCH_STATUS = 0
	BEGIN
	    DECLARE @TotalDates int = (select COUNT(*) from StaffBookingDate where StaffCalendarID = @bookingid)
		DECLARE @TotalPostedDates int = (select COUNT(*) from StaffBookingDate where StaffCalendarID = @bookingid AND StatusID = @PayrollStaffStatus)
	
		IF(@TotalDates = @TotalPostedDates)
		BEGIN
			update StaffCalendar
			set StaffCalendarStatusID = @PayrollStaffBookingStatus
			where StaffCalendarID = @bookingid
		END
	    FETCH NEXT FROM emp_cursor INTO @bookingid
	END
	CLOSE booking_cursor;
	DEALLOCATE booking_cursor;
END
GO