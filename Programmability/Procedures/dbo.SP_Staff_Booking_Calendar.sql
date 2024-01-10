SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Staff_Booking_Calendar]
(
@StartDate datetime,
@EndDate datetime,
@StaffID int,
@StaffCalendarID int
)
AS
/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2023/11/24
Last modified by  :     
Last modified     :     
Note			  :	   

***************************************************************************/
BEGIN
SELECT
SBD.BookingDateID AS id, 
CAST(SBD.StaffID as varchar(10)) as resourceId,
('<b>'+(ST.Value)+'</b> : '+(CONVERT(VARCHAR(10), CAST(SBD.StartTime AS TIME), 0) + ' - ' +CONVERT(VARCHAR(10), CAST(SBD.EndTime AS TIME), 0)) +
'<br/><b>Pay Rate</b> : ' + FORMAT(ISNULL(SBD.Payrate,0), 'N', 'en-us') + '<br/><b>Charge Rate</b> : ' + FORMAT(ISNULL(SBD.ChargeRate,0), 'N', 'en-us') + '<br/><b>Notes</b> :' + ISNULL(SBD.Notes,'') + '<br/>'+(CASE WHEN ISNULL(SCST.Value,'') = '' THEN '' ELSE '<span class="StatusBorder" style="width:auto !important;padding:5px 10px !important; background-color:' + ISNULL(SCST.Colour,'#000000') + ';">' + UPPER(ISNULL(SCST.Value,'')) + '</span>' END) +'<label class="btn btn-sm iconBtn" style="background-color:white;margin-left:5px;" onclick="DeleteBookingDate('+CAST(SBD.BookingDateID as varchar(10))+')"><span class="GlyphPro glyphicons-bin" style="color:red;"></span></label><br/>') as title, 
CONVERT(DATETIME, CONVERT(CHAR(8), SBD.Date, 112) + ' ' + CONVERT(CHAR(8), SBD.StartTime, 108)) as StartDate,
CONVERT(DATETIME, CONVERT(CHAR(8), SBD.Date, 112) + ' ' + CONVERT(CHAR(8), SBD.EndTime, 108)) as EnDate,
ISNULL(ST.Colour,'#000000') as backgroundColor,
'#fffff' as textColor,
SCST.Value AS [Status], 
SBD.Notes,
'' Subject,
ISNULL(SCST.Colour,'#000000') as StatusColor,
ST.Value as ShiftType
 FROM StaffBookingDate SBD
 LEFT JOIN Lookup SCST ON SBD.StatusID =SCST.LookupID
 LEFT JOIN Lookup ST ON SBD.ShiftTypeID =ST.LookupID
 WHERE (@StaffID IS NULL or SBD.StaffID = @StaffID)
 AND (@StaffCalendarID IS NULL or SBD.StaffCalendarID = @StaffCalendarID)
 AND CAST(SBD.Date as date) >= CAST(@StartDate as date) 
 AND CAST(SBD.Date as date) <= CAST(@EndDate as date)

END
GO