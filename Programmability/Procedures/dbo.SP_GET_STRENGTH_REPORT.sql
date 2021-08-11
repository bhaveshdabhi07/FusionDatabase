SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_GET_STRENGTH_REPORT]
@Date datetime
AS
--Created by : Bhavesh Dabhi
--Created date : 2020/04/09
--Modified by : 
--Last modified : 
--Comments		: 
select 
u.UserID,
u.FirstName +' '+u.Surname as UserName,
s.StaffPicture as UserImage,
s.StaffNum,
ISNULL(@Date,GETDATE()) as TimesheetDate,
CASE WHEN MAX(uc.ID) IS NULL THEN CAST(0 as bit) ELSE CAST(1 as bit) END IsPresent
from Users u 
join Staff s on u.StaffID = s.StaffID
left join (select * from User_clockIn where (@Date IS NULL AND (CAST(ClockIn as date) = CAST(GETDATE() as date))) 
OR (@Date IS Not NULL AND (CAST(ClockIn as date) = CAST(@Date as date)))) uc on uc.UserID = u.UserID
where isActive = 1
group by u.UserID,u.FirstName,u.Surname,s.StaffPicture,s.StaffNum
GO