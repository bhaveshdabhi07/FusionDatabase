SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SP_Timesheet_Avg_Per_Month] (@StartDate datetime, @EndDate datetime, @SelBusId INT = 0, @SelUserId INT = 0, @SelProjectId INT = 0, @SelManagerId INT = 0)

As

--Created by : Hal Fynn
--Created date : 2017/07/03 08:33
--Modified by : Bhavesh Dabhi
--Last modified : 2017/08/21 06:30 PM
--Modified by : Jigar Joshi
--Last modified : 2017/12/15 03:40 PM
/*
DECLARE @UserID  as Int --Not needed because handled by search filter default?
DECLARE @IsAdmin as Bit --Not needed because handled by search filter default?
DECLARE @SelBusId as Int = 0
DECLARE @SelUserId as Int = 0
DECLARE @SelProjectId as Int = 0
DECLARE @SelManagerId as Int = 0
DECLARE @StartDate as datetime
DECLARE @EndDate as datetime
SET @StartDate = '2017/06/21 09:27'
SET @EndDate = '2017/07/03 08:12'
*/

SELECT
sum(isnull(HoursDone,0)) / (CASE when DateDiff(Month,@StartDate, @EndDate) = 0 then 1 ELSE DateDiff(Month,@StartDate, @EndDate) END)
as [Value]
FROM Timesheet T
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON T.DeveloperID = U.UserID
--LEFT JOIN (SELECT ProjectID, JobDepartmentID FROM Projects) P
-- ON T.ProjectID = P.ProjectID
LEFT JOIN (SELECT StaffId, JobDepartment FROM Staff) S ON U.StaffID = S.StaffID
WHERE (T.Timesheetdate Between @StartDate AND  convert(varchar,DateAdd(day,1,@EndDate),111))
AND (isnull(S.JobDepartment,0) = @SelBusId OR @SelBusId = 0)
AND (T.DeveloperID  = @SelUserId OR @SelUserId = 0)
AND (T.ProjectID  = @SelProjectId OR @SelProjectId = 0)
AND (T.ProjectID in (SELECT ProjectID FROM PRojectManagers WHERE StaffID = @SelManagerId) OR @SelManagerId = 0)
GO