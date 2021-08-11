SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_UserNotificationCount]
AS
SELECT UserID, COUNT(*) AS NotificationCount FROM
Noticeboard_Notification
GROUP BY UserID
GO