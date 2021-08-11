SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_GEOFENCE_VS_TIME_CAPTURED_REPORT]
@StartDate datetime = null,
@EndDate datetime = null
AS
--Created By	: Bhavesh Dabhi
--CreatedDate	: 07/07/2020
select 
A.UserID,
s.Firstname +' '+s.Surname as UserName,
s.StaffID,
s.StaffPicture as StaffPic,
l.Value as BusinessUnit,
A.ProjectID,
A.TimesheetDate,
Convert(decimal(18,2),A.Hours) as TotalHours,
Convert(decimal(18,2),(CASE WHEN A.EnterTime IS NOT NULL AND A.ExitTime IS NOT NULL THEN DATEDIFF(hour, A.EnterTime, A.ExitTime) ELSE 0 END)) as TotalGeo
from 
(SELECT T1.DeveloperID as [UserID],
T1.ProjectID,
CAST(T1.TimesheetDate as DATE) as TimesheetDate,
SUM(isnull(HoursDone,0)) as [Hours],
(select Top 1 CreatedOn from ProjectsLocation where T1.ProjectID = ProjectID AND UserID = T1.DeveloperID 
AND Status = 'ENTER' AND CAST(CreatedOn as DATE) = CAST(T1.TimesheetDate as DATE) order by CreatedOn) as EnterTime,
(select Top 1 CreatedOn from ProjectsLocation where T1.ProjectID = ProjectID AND UserID = T1.DeveloperID 
AND Status = 'EXIT' AND CAST(CreatedOn as DATE) = CAST(T1.TimesheetDate as DATE) order by CreatedOn desc) as ExitTime
FROM Timesheet T1 
Where (@StartDate IS NULL OR CAST(T1.TimesheetDate as DATE) >= CAST(@StartDate as DATE))
AND (@EndDate IS NULL OR CAST(T1.TimesheetDate as DATE) <= CAST(@EndDate as DATE))
GROUP BY T1.DeveloperID,T1.ProjectID,CAST(T1.TimesheetDate as DATE)
) A
join Users u on A.UserID = u.UserID
join Staff s on u.StaffID = s.StaffID
left join Lookup l on s.JobDepartment = l.LookupID
order by s.Firstname,s.Surname, A.TimesheetDate
GO