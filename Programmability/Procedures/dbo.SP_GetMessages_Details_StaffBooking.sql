SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_GetMessages_Details_StaffBooking]
(@StaffID int)
as

--Created by		 :      Bhavesh Dabhi
--Created date       :      2024/09/09
--Last modified by   :      
--Last modified      :      
--Comment			 :		

Select 
	SC.StaffCalendarID as [BookingID],
	SB.BookingDateID,
	E.Company as [Client],
	 ISNULL(ST.Value,'None') as [JobRole],
	ISNULL(SS.Value,'None') as Status,
	ISNULL(SS.Colour,'#000000') as StatusColor,
	SB.[Date],
	SB.StartTime,
	SB.EndTime,
	ISNULL(SHT.Value,'None') as [ShiftType],
	ISNULL(SHT.Colour,'#000000') as ShiftTypeColor
From StaffBookingDate SB
Left Join StaffCalendar SC
ON SB.StaffCalendarID = SC.StaffCalendarID
LEFT JOIN Staff S
ON SB.StaffID = S.StaffID
Left Join Entity E
ON SC.EntityID = E.EntityID
Left Join Lookup ST
ON SC.JobRoleID = ST.LookupID
Left Join Lookup SS
ON SC.StaffCalendarStatusID = SS.LookupID
Left Join Lookup SHT
ON SB.ShiftTypeID = SHT.LookupID
Where SC.StaffCalendarID IS NOT NULL
AND SB.Date >= GETDATE()
AND SB.StaffID = @StaffID
GO