SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_STAFF_AVAILABILITY_APP]
(
@UserID int,
@FromDate datetime = null,
@ToDate datetime = null
)
AS
BEGIN
--Created by : BHAVESH DABHI
--Created date : 2023/10/30	
--Modified by : 	
--Last modified : 
--Comments    : 

SElect DISTINCT
bsa.StaffAvailabilityID,
s.StaffID,
s.Firstname + ' ' + ISNULL(s.Surname,'') as StaffName,
s.StaffPicture,
bsa.FromDate,
bsa.ToDate,
bsa.ShiftTypeID,
l.Value as ShiftType
From BookingStaffAvailability bsa
join Staff s on bsa.StaffID = s.StaffID
join Users u on s.StaffID = u.StaffID
left join Lookup l on bsa.ShiftTypeID = l.LookupID
where ISNULL(s.isActive,0) = 1 AND u.UserID = @UserID
AND ((@FromDate IS NULL AND @ToDate IS NULL) OR (CAST(bsa.FromDate as date) >= CAST(@FromDate as date) AND CAST(bsa.FromDate as date) <= CAST(@ToDate as date))
OR (CAST(bsa.ToDate as date) >= CAST(@FromDate as date) AND CAST(bsa.ToDate as date) <= CAST(@ToDate as date)))

END
GO