SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE VIEW [dbo].[V_TIMESHEET]
AS
SELECT T.TimesheetID
      ,E.Company AS [Company]
  ,T.EntityID
  ,P.ProjectID AS [ProjectNo]
  ,P.ProjectName AS [ProjectName]
  ,M.ModuleName AS [ModuleName]
  ,T.ModuleID AS [ModuleID]
  ,TimesheetDate AS [SearchTimesheetDate]
  ,CONVERT(VARCHAR,TimesheetDate,111) AS [TimesheetDate]
  ,U.Username AS [Developer]
  ,T.DeveloperID AS [UserID]
  ,HoursDone AS [HoursCaptured]
  ,CASE WHEN HoursDone < 1 THEN 1 ELSE Round(HoursDone,0)END AS [HoursRounded]
  ,CONVERT(VARCHAR,CAST(ISNULL(S.StaffRatePerc,0) AS MONEY),1) AS [DevRatePercent]
  ,(ISNULL(S.StaffRatePerc,0)/100)*ISNULL(HoursDone,0) AS [ActualHours]
  ,T.ProjectStatus
  ,CASE(isnull(T.OutOfSpec,0)) WHEN 0 THEN 'No' ELSE 'Yes' END AS [NotQuotedFor]
  ,CASE(isnull(T.NeedInvoice,0)) WHEN 0 THEN 'No' ELSE 'Yes' END AS [Billable]
  ,T.Approved
  ,T.Declined
  ,L.Value AS [TaskType]
  ,ISNULL(LEFT('00000000', 8- LEN(T.InvoiceNo)) + CONVERT(VARCHAR,T.InvoiceNo),'None') AS [InvoiceNo]
  ,DA.Notes
FROM Timesheet T
LEFT JOIN Projects P ON P.ProjectID = T.ProjectID
LEFT JOIN Entity E ON E.EntityID = P.EntityID
LEFT JOIN EntityContact EC ON EC.EntityContactID = P.EntityContactID
LEFT JOIN Modules M ON M.ModuleID = T.ModuleID
LEFT JOIN Users U ON U.UserID = T.DeveloperID
LEFT JOIN Staff S ON S.StaffID = U.StaffID
LEFT JOIN DevAppointment DA ON DA.DevApptID = T.DevApptID
LEFT JOIN [Lookup] L ON L.LookupID = DA.TaskTypeID


GO