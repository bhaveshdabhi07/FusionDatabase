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

DECLARE @PayrollStaffStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'PAYROLL_STAFF_BOOKING_STATUS')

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
END
GO