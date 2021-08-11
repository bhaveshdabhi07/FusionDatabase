SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_GetMessages_TimesheetDetails] (@UserID int, @TimesheetSection varchar(50))
AS

--Created by : Freddy Schlechter
--Created Date : 2020/04/03
--Modified By : Charl Wessels - van As 
--Modified Date : 2020/09/04
--Comment :

DECLARE @TimesheetOpenID  AS int
DECLARE @TimesheetPostedID AS int
DECLARE @TimesheetDeclinedID AS int
SET @TimesheetOpenID = (Select top 1 LookupID from Lookup where Class='devapptstatus' and Value='Open')
SET @TimesheetPostedID = (Select top 1 LookupID from Lookup where Class='devapptstatus' and Value='Posted')
SET @TimesheetDeclinedID = (Select top 1 LookupID from Lookup where Class='devapptstatus' and Value='Declined')


/********************************************************************************************
Un-Posted Timesheets
********************************************************************************************/
IF @TimesheetSection = 'TimeUnposted'
BEGIN
SELECT
P.ProjectName AS [ProjectName],
M.ModuleName AS [WorkCode],
CAST(T.TimesheetDate as date) as [Date],
CAST(T.HoursDone as varchar) + ' Hours' as [Hours]
FROM DevAppointment DA
Left Join Timesheet T
ON DA.DevapptID = T.DevApptID
Left Join Projects P
ON DA.ProjectID = P.ProjectID
Left Join Modules M
ON DA.ModuleID = M.ModuleID
WHERE T.DeveloperID = @UserID
AND DA.DevApptStatus = @TimesheetOpenID
END

/********************************************************************************************
Declined Timesheets
********************************************************************************************/

IF @TimesheetSection = 'TimeDeclined'
BEGIN
SELECT
P.ProjectName AS [ProjectName],
M.ModuleName AS [WorkCode],
CAST(T.TimesheetDate as date) as [Date],
CAST(T.HoursDone as varchar) + ' Hours' as [Hours]
FROM DevAppointment DA
Left Join Timesheet T
ON DA.DevapptID = T.DevApptID
Left Join Projects P
ON DA.ProjectID = P.ProjectID
Left Join Modules M
ON DA.ModuleID = M.ModuleID
WHERE T.DeveloperID = @UserID
AND DA.DevApptStatus = @TimesheetDeclinedID
END

/********************************************************************************************
Authorise Timesheets
********************************************************************************************/

IF @TimesheetSection = 'TimeForApproval'
BEGIN
SELECT
U.Firstname + ' ' + U.Surname AS [UserName],
'Entries (' + CAST(Count(T.TimesheetID) as varchar) + ')' AS [Entries],
CAST(Sum(T.HoursDone) as varchar) + ' Hours' AS [TotalTime]
FROM DevAppointment DA
Left Join Timesheet T
ON DA.DevapptID = T.DevApptID
Left Join Users U
ON T.DeveloperID = U.UserID
WHERE DA.ForUserID IN
(
SELECT UserID FROM OnlineTimesheetApproval OTA WHERE OTA.ForuserID = @UserID
UNION ALL
SELECT @UserID
)
AND DA.DevApptStatus = @TimesheetPostedID
Group By U.FirstName,U.Surname
END
GO