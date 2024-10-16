SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_GetEmailNotification]
(
@PrevDate datetime,
@Date datetime,
@NextDate datetime
)
as

--Created by         :      Bhavesh Dabhi
--Created date       :      2020/05/05
--Last modified by   :      dylan	
--Last modified      :      2024/10/16
--Comments		     :      made sql compile

DECLARE @Notifications AS TABLE
(
Header varchar(max),
SubTitle varchar(max),
Content varchar(max),
Date datetime,
UserID int,
FromUserID int,
TemplateID int,
Email varchar(100),
CCMailIDs nvarchar(max),
UserName varchar(5000),
FromUserName varchar(5000)
)

SELECT 
mp.MessageID,
mp.IsRepeatMessage,
mp.Interval,
mp.Title,
'' as SubTitle,
mp.Body,
--ISNULL(mp.NextDate,CAST(mp.SendDateTime as DATE) + CAST(mp.StartTime as datetime)) as NextDate, 
GETDATE() as NextDate, 
mp.ForUserID,
mp.FromUserID,
mp.TemplateID,
s.Email,
mp.CCMailIDs,
u.Firstname + ' ' + u.Surname as UserName,
uu.Firstname + ' ' + uu.Surname as FromUserName
into #mobilepush
FROM MobileAPP_PushMessages mp
join Users u on mp.ForUserID = u.UserID
join Staff s on u.StaffID = s.StaffID
left join Users uu on mp.FromUserID = uu.UserID
WHERE s.Email IS NOT NULL AND ISNULL(mp.IsMailMessage,0) = 1 AND 
ISNULL(mp.NextDate,DATEADD(millisecond,DATEDIFF(millisecond, 0, ISNULL(mp.StartTime,'00:00:00')),mp.SendDateTime)) IS NOT NULL 
AND ISNULL(mp.NextDate,DATEADD(millisecond,DATEDIFF(millisecond, 0, ISNULL(mp.StartTime,'00:00:00')),mp.SendDateTime)) >= @Date
AND ISNULL(mp.NextDate,DATEADD(millisecond,DATEDIFF(millisecond, 0, ISNULL(mp.StartTime,'00:00:00')),mp.SendDateTime)) < @NextDate

INSERT INTO @Notifications  ([Header],[SubTitle],[Content],[Date],[UserID],[FromUserID],TemplateID,Email,CCMailIDs,UserName,FromUserName)
SELECT 
Title,
'' as SubTitle,
Body,
NextDate, 
ForUserID,
FromUserID,
TemplateID,
Email,
CCMailIDs,
UserName,
FromUserName
from #mobilepush

UPDATE MobileAPP_PushMessages 
SET NextDate = (CASE WHEN uv.IsRepeatMessage = 1 AND uv.Interval = 'Hourly' THEN DATEADD(hour, 1, uv.NextDate)
WHEN uv.IsRepeatMessage = 1 AND uv.Interval = 'Daily' THEN DATEADD(day, 1, uv.NextDate)
WHEN uv.IsRepeatMessage = 1 AND uv.Interval = 'Weekly' THEN DATEADD(week, 1, uv.NextDate)
ELSE uv.NextDate END)
FROM #mobilepush AS uv
join MobileAPP_PushMessages tc on uv.MessageID = tc.MessageID
where uv.MessageID != 0 AND tc.MessageID = uv.MessageID

If (OBJECT_ID('tempdb..#mobilepush') Is Not Null)
Begin
Drop Table #mobilepush
End

SELECT [Header],[SubTitle],[Content],[Date],[UserID],[FromUserID],TemplateID,Email,CCMailIDs,UserName,FromUserName FROM @Notifications
GO