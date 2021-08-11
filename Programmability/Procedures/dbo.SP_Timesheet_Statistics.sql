SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SP_Timesheet_Statistics] (@StarDate datetime, @EndDate datetime, @SelBusId INT = 0, @SelUserId INT = 0, @SelProjectId INT = 0, @SelManagerId INT = 0)
As
--Created by      :     Hal Fynn
--Created date    :     2017/06/22 11:29
--Modified by     :     Bhavesh Dabhi
--Last modified   :     2017/08/22 11:00 AM
--Modified by     :     Jigar Joshi
--Last modified   :     2017/12/15 03:40 PM

---Comment : Week starting from monday for HoursWeek. In old SP, it started from saturday--------

/*
DECLARE @UserID  as Int --Not needed because handled by search filter default?
DECLARE @IsAdmin as Bit --Not needed because handled by search filter default?
DECLARE @SelBusId as Int = 0
DECLARE @SelUserId as Int = 0
DECLARE @SelProjectId as Int = 1509
DECLARE @SelManagerId as Int = 0
DECLARE @StartDate as datetime
DECLARE @EndDate as datetime
SET @StartDate = '2017/04/01'
SET @EndDate = '2017/04/30'
*/

SELECT
sum(CASE WHEN T.Timesheetdate BETWEEN  convert(varchar,@EndDate,111) AND convert(varchar,DateAdd(day,1,@EndDate),111) THEN isnull(HoursDone,0) ELSE 0 END)  as [HoursToday],
sum(CASE WHEN T.Timesheetdate BETWEEN  convert(varchar,dateadd(ww, datediff(ww, 0, @EndDate), 0),111) AND convert(varchar,DateAdd(day,1,@EndDate),111) THEN isnull(HoursDone,0) ELSE 0 END) as [HoursWeek],
sum(CASE WHEN Month(T.Timesheetdate) = Month(@EndDate) AND Year(T.TimesheetDate)  = Year(@EndDate) THEN isnull(HoursDone,0) ELSE 0 END)  as [HoursMonth],
sum(CASE WHEN Year(T.TimesheetDate)  = Year(@EndDate) THEN isnull(HoursDone,0) ELSE 0 END) as [HoursYear]
FROM Timesheet T
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
      ON T.DeveloperID = U.UserID
--LEFT JOIN (SELECT ProjectID, JobDepartmentID FROM Projects) P
--      ON T.ProjectID = P.ProjectID
LEFT JOIN (SELECT StaffId, JobDepartment FROM Staff) S
      ON U.StaffID = S.StaffID
WHERE T.Timesheetdate < convert(varchar,DateAdd(day,1,@EndDate),111)
AND (isnull(S.JobDepartment,0) = @SelBusId OR @SelBusId = 0)
AND (T.DeveloperID  = @SelUserId OR @SelUserId = 0)
AND (T.ProjectID  = @SelProjectId OR @SelProjectId = 0)
AND (T.ProjectID in (SELECT ProjectID FROM PRojectManagers WHERE StaffID = @SelManagerId) OR @SelManagerId = 0)
GO