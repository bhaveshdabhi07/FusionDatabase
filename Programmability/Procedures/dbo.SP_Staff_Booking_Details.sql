SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Staff_Booking_Details]
(
@StaffID int
)
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2022/02/05
Last modified by  :     Bhavesh Dabhi
Last modified     :     2025/01/20
Note			  :	    Changed order by of list to booking id

***************************************************************************/
BEGIN

SELECT
SC.StaffCalendarID AS id, 
sbd.Date,
sbd.StartTime,
sbd.EndTime,
SCST.Value AS [Status], 
ISNULL(SCST.Colour,'#000000') as StatusColor,
sbd.Notes,
ST.Value as ShiftType,
e.Company,
ec.FirstName + ' ' + ec.Surname as Contact,
p.JobCode + (CASE WHEN p.ProjectName IS NULL THEN '' ELSE ' - ' + p.ProjectName END) as JobName,
JR.Value as JobRole,
rr.Value as ReplaceReason,
stf.Firstname + ' ' + stf.Surname as ReplaceToName
 FROM StaffBookingDate sbd 
 join StaffCalendar AS SC on sbd.StaffCalendarID = SC.StaffCalendarID
 LEFT JOIN Lookup SCST ON sbd.StatusID =SCST.LookupID
 LEFT JOIN Lookup ST ON sbd.ShiftTypeID =ST.LookupID
  LEFT JOIN Lookup JR ON SC.JobRoleID =JR.LookupID
 LEFT JOIN Entity e on SC.EntityID = e.EntityID
 LEFT JOIN EntityContact ec on SC.EntityContactID = ec.EntityContactID
 LEFT JoiN Projects p on SC.JobID = p.ProjectID
 left join Lookup rr on sbd.ReplaceReasonID = rr.LookupID
left join Staff stf on sbd.ReplaceTo = stf.StaffID
 where sbd.StaffID = @StaffID
 order by sbd.StaffCalendarID desc
END
GO