SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE View [dbo].[RPT_CrossBBDReport]
as

select *
from
(
SELECT
  A.Unit,
  SUM(A.[Total Project Hours]) AS [Total Project Hours],
  A.[Resource Name],
  A.[Pollination Unit],
  A.[Total Time],
  A.[% Utilisation],
  A.TimesheetDate,
  A.CTC,
  A.[Other Unit Cost],
A.Division,
  A.StaffID ,
  A.BusinessID
FROM (SELECT
  LSJobDept.Value AS [Unit],
  (SELECT
    SUM(HoursDone)
  FROM Timesheet
  WHERE DeveloperID = T.DeveloperID)
  AS [Total Project Hours],
  ISNULL(S.Firstname, '') + ' ' + ISNULL(S.Surname, '') AS [Resource Name],
  LJobDept.Value AS [Pollination Unit],
  T.HoursDone AS [Total Time],
  (T.HoursDone / (SELECT SUM(HoursDone) FROM Timesheet WHERE DeveloperID = T.DeveloperID)) * 100 AS [% Utilisation],
 CONVERT(DATETIME,CONVERT(VARCHAR, T.TimesheetDate, 111)) AS [TimesheetDate],
 --CONVERT(VARCHAR,TimesheetDate,103) AS [TimesheetDate],
  '' AS [CTC],
  '' AS [Other Unit Cost],
  LDiv.LookupID as [Division],
  S.StaffID as [StaffID],
  S.JobDepartment as [BusinessID]
FROM Projects P
LEFT JOIN Lookup LJobDept
  ON LJobDept.LookupID = P.JobDepartmentID
LEFT JOIN Timesheet T
  ON T.ProjectID = P.ProjectID
LEFT JOIN DevAppointment DevAppt
  ON DevAppt.DevApptID = T.DevApptID
LEFT JOIN Users U
  ON U.UserID = T.DeveloperID
LEFT JOIN Staff S
  ON S.StaffID = U.StaffID
LEFT JOIN Lookup LSJobDept
  ON LSJobDept.LookupID = S.JobDepartment
left join Lookup LDiv on LDiv.LookupID =S.Departmentid
WHERE P.ProjectID IN (SELECT
  ProjectID
FROM Timesheet)
GROUP BY LSJobDept.Value,
         S.Firstname,
         S.Surname,
         LJobDept.Value,
         T.HoursDone,
         T.DeveloperID,
         T.TimesheetDate,
          LDiv.LookupID ,S.StaffID ,S.JobDepartment
          ) A

GROUP BY A.Unit,
         A.[Resource Name],
         A.[Pollination Unit],
         A.[Total Time],
         A.TimesheetDate,
         A.CTC,
         A.[Other Unit Cost],
         A.[% Utilisation],
         A.Division,
		A.StaffID ,
		A.BusinessID
      )Z
      where Z.Division in( select [Division] from [RPT_Parameters] where [ReportName]='CrossRep' and [Division] is not null )
      and Z.StaffID in (select cast([StaffID] as integer) from [RPT_Parameters] where [ReportName]='CrossRep' and [StaffID] is not null) 
      and Z.BusinessID in (select cast([BusinessID] as integer) from [RPT_Parameters] where [ReportName]='CrossRep' and [BusinessID] is not null) 
     

GO