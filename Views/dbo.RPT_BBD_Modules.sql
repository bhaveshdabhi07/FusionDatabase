SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO





CREATE View [dbo].[RPT_BBD_Modules]
as
SELECT
  A.[Resource],
  A.[Timeheet Date],
  A.Company,
  A.[Project No.],
  A.[Project Name],
  A.[Module Name],
  A.[Hours Rounded],
  A.[Actual Hours],
  A.Notes AS [Comments]
FROM (SELECT
   T.TimesheetDate AS [Timeheet Date],
  E.Company,
  P.ProjectNum AS [Project No.],
  P.ProjectName AS [Project Name],
  M.ModuleName AS [Module Name],
  CASE
    WHEN T.HoursDone < 1 THEN 1
    ELSE ROUND(T.HoursDone, 0)
  END AS [Hours Rounded],
  T.HoursDone AS [Actual Hours],
  T.ProjectStatus AS [Notes],
  ISNULL(SS.Firstname,'') + ' ' + ISNULL(SS.Surname,'') AS [Resource],
  1 AS [Rank],
   SS.Departmentid as [Division],
  SS.StaffID as [StaffID],
  SS.JobDepartment as [BusinessID]
FROM Timesheet T
LEFT JOIN Projects P
  ON P.ProjectID = T.ProjectID
LEFT JOIN Entity E
  ON E.EntityID = P.EntityID
LEFT JOIN EntityContact EC
  ON EC.EntityContactID = P.EntityContactID
LEFT JOIN Modules M
  ON M.ModuleID = T.ModuleID
LEFT JOIN Users U
  ON U.UserID = T.DeveloperID
LEFT JOIN Staff SS
  ON SS.StaffID = U.StaffID
LEFT JOIN DevAppointment DAPPT
  ON DAPPT.DevApptID = T.DevApptID
LEFT JOIN Lookup L
  ON L.LookupID = DAPPT.TASKTYPEID
LEFT JOIN Entity SE
  ON SS.SupplierID = SE.EntityID
LEFT JOIN Lookup LS
  ON SS.Departmentid = LS.LookupID
LEFT JOIN (SELECT
  ModuleID,
  MAX(FName) AS [Sub Task]
FROM ClientActivityListItem
GROUP BY ModuleID) CALI
  ON T.ModuleID = CALI.ModuleID
LEFT JOIN Lookup PT
  ON PT.LookupID = P.projectTypeID 

  ) A
  --  where A.Division in( select    [Division] from [RPT_Parameters] where [ReportName]='Acturis' and [Division] is not null )
  --    and A.StaffID in (select cast([StaffID] as integer) from [RPT_Parameters] where [ReportName]='Acturis' and [StaffID] is not null) 
  --    and A.BusinessID in (select cast([BusinessID] as integer) from [RPT_Parameters] where [ReportName]='Acturis' and [BusinessID] is not null) 
  --    and
  where(  [Timeheet Date]between (select [StartDate]  from [RPT_Parameters] where [ReportName]='ActurisT'and [StartDate] IS not null )
  AND (select  [EndDate]  from [RPT_Parameters] where [ReportName]='ActurisT' and [EndDate] is not null))






GO