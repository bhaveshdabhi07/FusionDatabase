SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[GetClientConstraints] 
(@ClientConstraintsID INT)
AS
SELECT  MessageQuota, DataQuota, HourlyMessageQuota, DailyMessageQuota, DailyDataQuota, HourlyDataQuota, WeeklyMessageQuota, 
WeeklyDataQuota, MonthlyMessageQuota, MonthlyDataQuota, MessagesUsed, DataUsed, LastDataReset, LastMessageReset, TimeOffset, WeeklyResetDay,
IgnoreMessageQuota, IgnoreDataQuota
FROM ClientConstraints
WHERE ClientConstraintsID = @ClientConstraintsID
GO