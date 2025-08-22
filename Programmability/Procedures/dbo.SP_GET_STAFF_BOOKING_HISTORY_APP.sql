SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_STAFF_BOOKING_HISTORY_APP]  
(  
@UserID int,  
@JobRole varchar(500) = null,  
@Status int = null,  
@FromDate datetime = null,  
@ToDate datetime = null  
)  
AS  
--Created by : ??    
--Created date : ??    
--Modified by :  Hemendra
--Last modified : 2025/01/07
--Comments    :  Add Address Column
    
DECLARE @UserLevelID int = (select UserlevelID from Users where UserID = @UserID)  
  
select DISTINCT  
sc.StaffCalendarID,  
sbd.BookingDateID,  
e.Company,  
ec.FirstName + ' ' + ec.Surname as ContactName,  
ss.Firstname + ' ' + ss.Surname as StaffName,  
ss.StaffPicture,  
st.Value as ShiftType,  
l.Value as JobRole,  
sbd.Date,  
sbd.StartTime,  
sbd.EndTime,  
sbd.StatusID,  
s.Value as Status,  
ISNULL(s.Colour,'#000000') as StatusColor,  
sbd.Notes,  
rr.Value as ReplaceReason,  
stf.Firstname + ' ' + stf.Surname as ReplaceToName,  
div.Value as Division,  
bs.Value as BookingStatus,  
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = sc.StaffCalendarStatusID AND isListStatus = 1 AND ClassType = 'BookingStatus'),  
ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLevelID AND StatusID = sc.StaffCalendarStatusID AND isListStatus = 1 AND ClassType = 'BookingStatus'),'#000000')) as BookingStatusColor,  
sbd.TimesheetPONumber,  
sbd.ImagePath,  
(CASE WHEN T.TimesheetID IS NULL THEN CAST(0 as bit) ELSE CAST(1 as bit) END) as isCaptured ,
 sc.PONumber as PONumber,
 sbd.Reference  as ReferenceNo,
   LTRIM(RTRIM(
        ISNULL(ead.Address1, '') + ' ' +
        ISNULL(ead.Address2, '') + ' ' +
        ISNULL(ead.Address3, '') + ' ' +
        ISNULL(ead.City, '') + ' ' +
        ISNULL(ead.Country, '')
    )) as Address
from StaffBookingDate sbd  
join Staff ss on sbd.StaffID = ss.StaffID  
join Users u on sbd.StaffID = u.StaffID  
join StaffCalendar sc on sbd.StaffCalendarID = sc.StaffCalendarID  
left join Entity e on sc.EntityID = e.EntityID  
left join EntityContact ec on sc.EntityContactID = ec.EntityContactID  
left join Lookup l on sc.JobRoleID = l.LookupID  
left join Lookup s on sbd.StatusID = s.LookupID  
left join Lookup bs on sc.StaffCalendarStatusID = bs.LookupID  
left join Lookup rr on sbd.ReplaceReasonID = rr.LookupID  
left join Lookup st on sbd.ShiftTypeID = st.LookupID  
left join Staff stf on sbd.ReplaceTo = stf.StaffID  
left join Lookup div on ss.Departmentid = div.LookupID  
Left JOIN Timesheet T    
 ON T.TimesheetDate = CONVERT(DATETIME, CONVERT(CHAR(8), sbd.Date, 112) + ' ' + CONVERT(CHAR(8), sbd.StartTime, 108)) AND T.DeveloperID = u.UserID     
 AND T.DocID = sc.StaffCalendarID AND T.ModuleID = sbd.ModuleID AND T.ProjectID = sc.ProjectID AND T.EntityID = e.EntityID  
 LEFT JOIN (
    SELECT MIN(EntityAddressID) AS EntityAddressID, EntityID 
    FROM EntityAddress
    WHERE IsDefault = 1 AND AddressType = 'Physical'
    GROUP BY EntityID
) EA ON EA.EntityID = e.EntityID

LEFT JOIN (
    SELECT MIN(EntityAddressID) AS EntityAddressID, EntityID 
    FROM EntityAddress 
    WHERE AddressType = 'Physical'
    GROUP BY EntityID
) EA1 ON EA1.EntityID = e.EntityID
LEFT JOIN EntityAddress EAD
    ON EAD.EntityAddressID = ISNULL(EA.EntityAddressID, EA1.EntityAddressID)

where u.UserID = @UserID  
AND (@JobRole IS NULL OR l.Value LIKE '%'+ @JobRole +'%')  
AND (@Status IS NULL OR sbd.StatusID = @Status)  
AND (@FromDate IS NULL OR CAST(sbd.Date as date) >= CAST(@FromDate as date))  
AND (@ToDate IS NULL OR CAST(sbd.Date as date) <= CAST(@ToDate as date))
GO