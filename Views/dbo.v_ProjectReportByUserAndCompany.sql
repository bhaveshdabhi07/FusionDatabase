SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[v_ProjectReportByUserAndCompany]
AS
SELECT TOP 100 PERCENT
  E.Company AS [Company],
  ISNULL(U.FirstName, '') + ' ' + ISNULL(U.Surname, '') AS [User],
  P.ProjectName AS [Project Name],
  M.ModuleName AS [Module Name],
  ROUND(SUM(ISNULL(HoursCaptured, 0)), 2) AS [Captured Hours],
  CONVERT(VARCHAR, T.TimesheetDate, 111) AS [Timesheet Date]
FROM Projects P
--Client
LEFT JOIN (SELECT
  entityID,
  Company
FROM Entity) E
  ON P.EntityID = E.EntityID
--Timesheets
LEFT JOIN (SELECT
  ProjectID,
  SUM(CAST(DATEDIFF(n, [Date], EndDate) AS FLOAT) / 60) AS [HoursCaptured],
  EndDate,
  DevApptID,
  ModuleID
FROM DevAppointment
GROUP BY ProjectID,
         endDate,
         DevApptID,
         ModuleID) DA
  ON P.ProjectID = DA.ProjectID
LEFT JOIN Timesheet T
  ON T.DevApptID = DA.DevApptID
--Users
LEFT JOIN Users U
  ON U.UserID = T.DeveloperID
--Modules
LEFT JOIN Modules M
  ON M.ModuleID = DA.ModuleID
--WHERE
WHERE ISNULL(T.TimesheetDate, '') <> ''
GROUP BY P.ProjectName,
         E.Company,
         U.FirstName,
         U.Surname,
         T.TimesheetDate,
         M.ModuleName
ORDER BY P.ProjectName

GO