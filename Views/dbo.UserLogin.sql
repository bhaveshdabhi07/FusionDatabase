SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE View  [dbo].[UserLogin]
as
select   Top 100 percent
ID,
S.Firstname,
S.Surname ,
CONVERT(VARCHAR(10), [Date], 111) as [Date Logged In],
CONVERT(VARCHAR(10), [Date], 108) as [Time Logged In]
from Loggin_report LR
Left Join Users U ON U.UserID = LR.UserID
Left Join Staff S ON U.StaffID = S.StaffID
GO