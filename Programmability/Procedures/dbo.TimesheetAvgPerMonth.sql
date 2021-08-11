SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[TimesheetAvgPerMonth]

@userID INT,
@isAdmin BIT,
@selBusId INT=null,
@selUserId INT=null,
@selProjectId INT=null,
@selManagerId INT=null,
@StartDate DATETIME,
@EndDate DATETIME
As

--Created by	:	Jignesh
--Created date	:	2017/07/03 11:29
--Last modified	:	2017/07/03 09:59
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
sum(isnull(HoursDone,0)) / DateDiff(Month,@StartDate, @EndDate) + 1 as [Value]
FROM Timesheet T
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON T.DeveloperID = U.UserID
LEFT JOIN (SELECT ProjectID, JobDepartmentID FROM Projects) P
ON T.ProjectID = P.ProjectID
WHERE (T.Timesheetdate Between @StartDate AND  convert(varchar,DateAdd(day,1,@EndDate),111))
AND (isnull(P.JobDepartmentID,0) = @SelBusId OR @SelBusId = 0)
AND (T.DeveloperID  = @SelUserId OR @SelUserId = 0)
AND (T.ProjectID  = @SelProjectId OR @SelProjectId = 0)
AND (T.ProjectID in (SELECT ProjectID FROM PRojectManagers WHERE StaffID = @SelManagerId) OR @SelManagerId = 0)
GO