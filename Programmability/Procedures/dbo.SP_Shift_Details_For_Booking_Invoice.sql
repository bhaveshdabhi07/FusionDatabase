SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Shift_Details_For_Booking_Invoice]
(
@BookingID int,
@Reference varchar(200)
)
AS
--------------------------------------------  
--Created By		:  Bhavesh Dabhi 
--Created Date		:  08/06/2024
--Modified by		:  Bhavesh Dabhi
--Modified Date		:  18/07/2024 
--Comments			:  Added checks for Reference filter for blank space
--------------------------------------------  
DECLARE @PayrollStaffStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'PAYROLL_STAFF_SHIFT_BOOKING_STATUS')
Select 
	SB.BookingDateID,
	Convert(decimal(18,2),ISNULL(SB.ChargeRate,0) * ISNULL(SB.[TotalHours],ISNULL(SB.[Hours],0))) as [TotalPay],
	SB.Date,
	SB.StartTime,
	SB.EndTime,
	SB.StaffID,
	ISNULL(S.StaffNum,'') as StaffNum,
	ISNULL(S.Firstname,'') + ISNULL(' ' + S.Surname,'') as StaffName,
	ISNULL(SHT.Value,'None') as [ShiftType],
	Convert(decimal(18,2),ISNULL(SB.Payrate,0)) as [Payrate],
	Convert(decimal(18,2),ISNULL(SB.ChargeRate,0)) as [ChargeRate],
	Convert(decimal(18,2),ISNULL(SB.TotalHours,ISNULL(SB.Hours,0))) as Hours,
	SB.StatusID,
	(CASE WHEN isNumeric(ISNULL(SHT.info,0)) != 0 THEN CAST(SHT.info as bigint) ELSE null END) as StockID,
	SB.Reference,
	T.TimesheetID
From StaffBookingDate SB
Left Join StaffCalendar SC
ON SB.StaffCalendarID = SC.StaffCalendarID
LEFT JOIN Staff S
ON SB.StaffID = S.StaffID
LEFT JOIN Users devUser
ON SB.StaffID = devUser.StaffID
Left Join Lookup SHT
ON SB.ShiftTypeID = SHT.LookupID
Left Join Users EB
ON SB.ExportedBy = EB.UserID
Left JOIN Timesheet T  
 ON T.TimesheetDate = CONVERT(DATETIME, CONVERT(CHAR(8), SB.Date, 112) + ' ' + CONVERT(CHAR(8), SB.StartTime, 108)) AND T.DeveloperID = devUser.UserID   
 AND T.DocID = SC.StaffCalendarID AND T.ModuleID = SB.ModuleID AND T.ProjectID = SC.ProjectID AND T.EntityID = SC.EntityID

Where SC.StaffCalendarID = @BookingID
AND (ISNULL(@Reference,'') = ''  OR SB.Reference LIKE '%'+@Reference+'%')
AND SB.StatusID = @PayrollStaffStatus
GO