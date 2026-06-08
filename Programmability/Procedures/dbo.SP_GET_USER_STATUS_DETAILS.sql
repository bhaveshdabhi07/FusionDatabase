SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_USER_STATUS_DETAILS]
@UserID int,
@IsAdmin bit
AS
--Created by : Bhavesh Dabhi
--Created date : 2020/04/09
--Modified by : Bhavesh Dabhi
--Last modified : 2020/05/11
--Comments		: Added the clock in clock out date in status notification
select 
u.UserID,
u.FirstName +' '+u.Surname as UserName,
s.StaffPicture as UserImage,
l.Value as BreakTypeName,
(CASE WHEN uc.ClockOut IS NULL THEN 'CLOCK IN' ELSE 'CLOCK OUT' END) as InsertType,
uc.CreatedDate,
uc.BackTime as BackDateTime,
l.Colour as BreakTypeColor,
ISNULL(uc.ClockOut,uc.ClockIn) as [Date]
from User_clockIn uc 
join Users u on uc.UserID = u.UserID
join Staff s on u.StaffID = s.StaffID
left join Lookup l on uc.BreakType = l.LookupID
where ISNULL(s.isActive,0) = 1
AND (@IsAdmin = 1 OR (@IsAdmin = 0 AND u.UserID = @UserID))
GO