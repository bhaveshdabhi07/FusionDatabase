SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Update_Staff_Booking_Payroll_Data]
(
@StartDate datetime = null,
@EndDate datetime = null,
@DivisionID nvarchar(max) = null,
@CreatedBy nvarchar(max) = null,
@Status nvarchar(max) = null,
@ClientName varchar(500) = null,
@BookingIDs nvarchar(max) = null,
@UserID int,
 @Assignee nvarchar(max) = null,
@TimesheetCreatedStartDate datetime = null,
@TimesheetCreatedEndDate datetime = null
)
AS
/***************************************************************************  
Created by        :      
Created date      :      
Last modified by  :     Bhavesh Dabhi
Last modified     :     2025/02/21  
Comments		  :     Changed function to set the status value only bookings that updated
***************************************************************************/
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

Declare @StaffCalendarIDs Table    
(    
  StaffCalendarID int    
)  

IF(@Assignee IS NOT NULL)
BEGIN
	insert into @StaffCalendarIDs
	select StaffCalendarID from StaffCalendarAssignee
	where CharIndex(',' + CAST(StaffID as varchar) +',' ,  ',' + @Assignee + ',') > 0
END

DECLARE @PayrollStaffStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'PAYROLL_STAFF_SHIFT_BOOKING_STATUS')
DECLARE @PayrollStaffBookingStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'PAYROLL_STAFF_BOOKING_STATUS')
DECLARE @PostedStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'POSTED_STATUS_FOR_TIMESHEET_CREATE')

IF OBJECT_ID(N'tempdb..#tblBookingDates', 'U') IS NOT NULL BEGIN DROP TABLE #tblBookingDates END
CREATE TABLE #tblBookingDates
(
	ID int Identity(1,1),
	BookingDateID int,
	StaffCalendarID int
)


IF(ISNULL(@PayrollStaffStatus,'') != '')
BEGIN
insert into #tblBookingDates(BookingDateID,StaffCalendarID)select SB.BookingDateID, SB.StaffCalendarID 
From StaffBookingDate SB
Left Join StaffCalendar SC
ON SB.StaffCalendarID = SC.StaffCalendarID
Left Join Entity E
ON SC.EntityID = E.EntityID
LEFT JOIN Staff S
ON SB.StaffID = S.StaffID
LEFT JOIN Users SU
ON S.StaffID = SU.StaffID
Left JOIN Timesheet T  
 ON T.TimesheetDate = CONVERT(DATETIME, CONVERT(CHAR(8), SB.Date, 112) + ' ' + CONVERT(CHAR(8), SB.StartTime, 108)) AND T.DeveloperID = SU.UserID   
 AND T.DocID = SC.StaffCalendarID AND T.ModuleID = SB.ModuleID AND T.ProjectID = SC.ProjectID AND T.EntityID = E.EntityID 
Where SC.StaffCalendarID IS NOT NULL
AND (@ClientName IS NULL OR E.Company LIKE '%'+E.Company+'%')
AND (@CreatedBy is null OR CharIndex(',' + convert(varchar,SC.CreatedBy) +',' ,  ',' + @CreatedBy + ',') > 0)
AND (@DivisionID is null OR SC.JobRoleID IN (select JobRoleID from @JobRoleIDs))
AND (@Status IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)
AND ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(SB.Date as date) >= CAST(@StartDate as date) AND CAST(SB.Date as date) <= CAST(@EndDate as date)))
AND (@BookingIDs IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarID) +',' ,  ',' + @BookingIDs + ',') > 0)
AND (@Assignee IS NULL OR SC.StaffCalendarID IN (select StaffCalendarID from @StaffCalendarIDs))
AND ((@TimesheetCreatedStartDate IS NULL AND @TimesheetCreatedEndDate IS NULL) OR (CAST(T.CapturedDate as date) >= CAST(@TimesheetCreatedStartDate as date) AND CAST(T.CapturedDate as date) <= CAST(@TimesheetCreatedEndDate as date)))
AND (SB.StatusID = @PostedStatus)

update StaffBookingDateset StatusID = @PayrollStaffStatus,DateExported = GETDATE(),ExportedBy = @UserID
where BookingDateID IN (select BookingDateID from #tblBookingDates)

END
IF((select COUNT(*) from #tblBookingDates) > 0)
BEGIN
	DECLARE @bookingid int
	DECLARE booking_cursor CURSOR FOR
	SELECT DISTINCT StaffCalendarID from #tblBookingDates
	
	OPEN booking_cursor
	
	FETCH NEXT FROM booking_cursor INTO @bookingid
	
	WHILE @@FETCH_STATUS = 0
	BEGIN
	    DECLARE @TotalDates int = (select COUNT(*) from StaffBookingDate where StaffCalendarID = @bookingid)
		DECLARE @TotalPostedDates int = (select COUNT(*) from StaffBookingDate where StaffCalendarID = @bookingid AND StatusID = @PayrollStaffStatus)
	
		IF(@TotalDates = @TotalPostedDates)
		BEGIN

			Declare @OldStaffCalendarStatusID int = (select StaffCalendarStatusID from StaffCalendar where StaffCalendarID = @bookingid)

			insert into StaffBookingStatus_Log(StaffCalendarID,OldStatusID,NewStatusID,Date,UserID)
			values(@bookingid,@OldStaffCalendarStatusID,@PayrollStaffBookingStatus,GETDATE(),@UserID)

			update StaffCalendar
			set StaffCalendarStatusID = @PayrollStaffBookingStatus
			where StaffCalendarID = @bookingid
		END
	    FETCH NEXT FROM booking_cursor INTO @bookingid
	END
	CLOSE booking_cursor;
	DEALLOCATE booking_cursor;
END
GO