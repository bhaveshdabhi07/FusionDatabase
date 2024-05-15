SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_UserDash_Timesheet_Summary]
(
@UserID int,
@StartDate datetime = null,
@EndDate datetime = null
)
AS
--------------------------------------------  
--Created By	:	Bhavesh Dabhi 
--Created Date	:	08/05/2024 
--Modified by	:   
--Modified Date : 
--Comments		:   
--------------------------------------------  
DECLARE @CurrentDate as date 
DECLARE @Calendar TABLE
(
Calday datetime,
WorkDay int
)

IF(@StartDate IS NULL)
BEGIN
	set @StartDate = (select DATEADD(mm, DATEDIFF(m,0,GETDATE()),0))
END

IF(@EndDate IS NULL)
BEGIN
	set @EndDate = GETDATE()
END

SET @CurrentDate = @StartDate
WHILE @CurrentDate <= @EndDate
BEGIN
	INSERT INTO @Calendar (CalDay)
	SELECT @CurrentDate 
	SET @CurrentDate = dateadd(d, 1, @CurrentDate)
END

select
SUM(CONVERT(float,A.Hours)) as TotalHours,
SUM(CONVERT(float,A.LeaveHours)) as LeaveHours,
SUM(CONVERT(float,A.OvertimeHours)) as OvertimeHours,
SUM(CONVERT(float,A.EstimatedHours)) as EstimatedHours
from(
select 
u.UserID,
ISNULL(T.HoursDone,0) as [Hours],
(CASE WHEN MTRC.Value Like '%Leave%' THEN ISNULL(T.HoursDone,0) ELSE 0 END) as [LeaveHours],
CASE WHEN ISNULL(T.HoursDone,0) -  (CASE WHEN MTRC.Value Like '%Leave%' THEN ISNULL(T.HoursDone,0) ELSE 0 END) -
(CASE WHEN MTRC.Value Like '%Travel%' THEN ISNULL(T.HoursDone,0) ELSE 0 END)  >  ISNULL(LPD.HoursPerDay,8) AND
isnull(S.isContract,0) = 0 THEN ISNULL(T.HoursDone,0) - ISNULL(LPD.HoursPerDay,8) -
(CASE WHEN MTRC.Value Like '%Leave%' THEN ISNULL(T.HoursDone,0) ELSE 0 END) -
(CASE WHEN MTRC.Value Like '%Travel%' THEN ISNULL(T.HoursDone,0) ELSE 0 END)
ELSE
0
END  as [OvertimeHours],
ISNULL(LPD.HoursPerDay,8) as EstimatedHours
FROM Users u
JOIN Staff s on u.StaffID = s.StaffID
JOIN (SELECT LeavedefaultID, HoursPerDay, WorkDays FROM LeaveProfileDetails) LPD
ON isnull(S.LeaveProfileID,0) = isnull(LPD.LeavedefaultID,0)
JOIN @Calendar C
	ON CHARINDEX(CONVERT(VARCHAR,DATEPART(dw, C.Calday)), ISNULL(LPD.WorkDays, '2,3,4,5,6') ) > 0
LEFT JOIN Timesheet T ON T.DeveloperID = u.UserID AND Convert(date,T.TimesheetDate) = C.Calday
LEFT JOIN DevAppointment dev
on T.DevApptID = dev.DevApptID
LEFT JOIN (SELECT ModuleID, ModuleName,TimesheetReportCatID FROM Modules) M
ON T.ModuleID = M.ModuleID
LEFT JOIN Lookup MTRC
ON M.TimesheetReportCatID = MTRC.LookupID
WHERE 
C.Calday >= isnull(S.DateEmployed,'1900/01/01')
AND C.Calday <= (CASE WHEN ISNULL(S.isActive,0) = 0 THEN isnull(S.TerminationDate, getdate()) ELSE @EndDate END) 
AND u.UserID = 1) A
group by A.UserID
GO