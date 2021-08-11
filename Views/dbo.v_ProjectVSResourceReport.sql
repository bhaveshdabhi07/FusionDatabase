SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[v_ProjectVSResourceReport]
AS
SELECT DISTINCT
  MA.ModAssID,
  ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,'') AS [Resource],
  LDiv.Value AS [Division],
  L.Value AS [Business Unit],
  P.DateStart AS [Project Start Date],
  P.DateEnd AS [Project End Date],
  P.ProjectName AS [Project],
  M.ModuleName AS [Module],
  ISNULL(LRC.Value,'') AS [Timesheet Report Category]
FROM ModuleAssignees MA
LEFT JOIN Staff S ON S.StaffID = MA.StaffID
LEFT JOIN Lookup L ON L.LookupID = S.JobDepartment
LEFT JOIN Modules M ON M.ModuleID = MA.ModuleID
LEFT JOIN Projects P ON P.ProjectID = M.ProjectID
LEFT JOIN Lookup LRC ON LRC.LookupID = M.TimesheetReportCatID
LEFT JOIN Lookup LDiv ON LDiv.LookupID = P.DivID
WHERE ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,'') <> '' AND ISNULL(P.ProjectName, '') <> '' AND ISNULL(M.ModuleName,'') <> '' 

GO