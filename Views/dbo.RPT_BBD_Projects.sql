SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE View [dbo].[RPT_BBD_Projects]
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
  A.Notes AS [Comments],
  A.[RefNo],
  A.[Rate Amount],
  A.[Total Amount] 
FROM (SELECT
  --CONVERT(VARCHAR, T.TimesheetDate, 103) AS [Timeheet Date],
   CONVERT(DATETIME,CONVERT(VARCHAR, T.TimesheetDate, 111)) AS [Timeheet Date],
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
  SS.JobDepartment as [BusinessID],
  DAPPT.InvoiceNo  as [RefNo],
  isnull(RCR.RateAmount,0) [Rate Amount],
 isnull(RCR.RateAmount,0)* T.HoursDone as [Total Amount]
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
LEFT JOIN (SELECT ProjectID, ModuleID, ConsultantID, max(RateAmount) as [RateAmount] FROM RateCardAmount WHERE isnull(IsCostToCompany,0) = 0 GROUP BY ProjectID, ModuleID,ConsultantID) RCR
    ON DAPPT.ProjectID = RCR.ProjectID AND DAPPT.ModuleID = RCR.ModuleID AND SS.StaffID = RCR.ConsultantID
  ) A
    where A.Division in( select    [Division] from [RPT_Parameters] where [ReportName]='Project Report' and [Division] is not null )
      and A.StaffID in (select cast([StaffID] as integer) from [RPT_Parameters] where [ReportName]='Project Report' and [StaffID] is not null) 
      and A.BusinessID in (select cast([BusinessID] as integer) from [RPT_Parameters] where [ReportName]='Project Report' and [BusinessID] is not null) 



GO