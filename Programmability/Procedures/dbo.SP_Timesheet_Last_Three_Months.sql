SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SP_Timesheet_Last_Three_Months]  (@StartDate datetime, @EndDate datetime, @SelBusId INT = 0, @SelUserId INT = 0, @SelProjectId INT = 0, @SelManagerId INT = 0)
As

--Created by : Hal Fynn
--Created date : 2017/07/03 08:30
--Modified By   :   Joshi Jigar
--Last modified : 2017/12/15 15:40
/*
DECLARE @UserID  as Int --Not needed because handled by search filter default?
DECLARE @IsAdmin as Bit --Not needed because handled by search filter default?
DECLARE @SelBusId as Int = 0
DECLARE @SelUserId as Int = 0
DECLARE @SelProjectId as Int = 0
DECLARE @SelManagerId as Int = 0
DECLARE @StartDate as datetime
DECLARE @EndDate as datetime
SET @StartDate = '2017/06/21'
SET @EndDate = '2017/07/30'
*/

SELECT
isnull(SUM(CASE when year(T.TimesheetDate) = year(DateAdd(month,-2,@EndDate)) AND  month(T.TimesheetDate) = month(DateAdd(month,-2,@EndDate)) THEN isnull(HoursDone,0) ELSE 0 END),0) AS [Month1],
isnull(SUM(CASE when year(T.TimesheetDate) = year(DateAdd(month,-1,@EndDate)) AND  month(T.TimesheetDate) = month(DateAdd(month,-1,@EndDate)) THEN isnull(HoursDone,0) ELSE 0 END),0) AS [Month2],
isnull(SUM(CASE when year(T.TimesheetDate) = year(DateAdd(month,0,@EndDate)) AND  month(T.TimesheetDate) = month(DateAdd(month,0,@EndDate)) THEN isnull(HoursDone,0) ELSE 0 END),0) AS [Month3],
COUNT(DISTINCT T.DeveloperID) [Users]
FROM Timesheet T
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON T.DeveloperID = U.UserID
--LEFT JOIN (SELECT ProjectID, JobDepartmentID FROM Projects) P
-- ON T.ProjectID = P.ProjectID
LEFT JOIN (SELECT StaffId, JobDepartment FROM Staff) S ON U.StaffID = S.StaffID
WHERE (T.Timesheetdate between  convert(varchar,DateAdd(month,-4,@EndDate),111) AND convert(varchar,DateAdd(day,1,@EndDate),111))
AND (isnull(S.JobDepartment,0) = @SelBusId OR @SelBusId = 0)
AND (T.DeveloperID  = @SelUserId OR @SelUserId = 0)
AND (T.ProjectID  = @SelProjectId OR @SelProjectId = 0)
AND (T.ProjectID in (SELECT ProjectID FROM PRojectManagers WHERE StaffID = @SelManagerId) OR @SelManagerId = 0)
GO