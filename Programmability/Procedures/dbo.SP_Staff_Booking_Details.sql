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
Last modified by  :     
Last modified     :     
Note			  :	   

***************************************************************************/
BEGIN

SELECT
SC.StaffCalendarID AS id, 
sc.StartDate,
sc.EndDate,
SCT.Value as CalenderType,
SCST.Value AS [Status], 
SC.Description,
ST.Value as ShiftType,
e.Company,
ec.FirstName + ' ' + ec.Surname as Contact,
p.JobCode + (CASE WHEN p.ProjectName IS NULL THEN '' ELSE ' - ' + p.ProjectName END) as JobName
 FROM StaffCalendar AS SC
 JOIN StaffBookingMapping sbm on SC.StaffCalendarID = sbm.StaffCalendarID
 LEFT JOIN Lookup SCT ON SC.StaffCalendarTypeID =SCT.LookupID
 LEFT JOIN Staff STF ON SC.StaffID = STF.StaffID 
 LEFT JOIN Users USR ON STF.StaffID = USR.UserID
 LEFT JOIN Lookup SCST ON SC.StaffCalendarStatusID =SCST.LookupID
 LEFT JOIN Lookup ST ON SC.ShiftTypeID =ST.LookupID
 LEFT JOIN Entity e on SC.EntityID = e.EntityID
 LEFT JOIN EntityContact ec on SC.EntityContactID = ec.EntityContactID
 LEFT JoiN Projects p on SC.JobID = p.ProjectID
 where sbm.StaffID = @StaffID
 order by sc.StartDate
END
GO