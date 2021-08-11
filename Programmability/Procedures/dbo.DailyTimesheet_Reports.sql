SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE  proc [dbo].[DailyTimesheet_Reports] 
@SDate as datetime
,@EDate as datetime
,@EID as bigint

as

SET NOCOUNT ON;

SELECT  DISTINCT

  T.ID as [DevApptID],
  DATEPART(WEEK, T.TimesheetDate) AS [Week],
  E.Company AS [Company],
  E.EntityID as EID,
  SE.Company AS [Supplier],
  P.ProjectID AS [Project No.],
  ISNULL(PT.Value, '') AS [Project Type],
  P.ProjectName AS [Project Name],
  P.ProjectNum AS [Project Code],
  CASE
    WHEN ISNULL(P.ProjectNum, '') <> '' THEN ISNULL(P.ProjectNum, '') + ' - ' + ISNULL(P.ProjectName, '')
  END AS [Project Code and Name],
  M.ModuleName AS [Module Name],
  LModStatus.Value AS [Module Status],
  JobDept.Value AS [Business Unit],
  DAPPT.Notes AS [Description],
  CONVERT(VARCHAR, T.TimesheetDate, 103) AS [Timeheet Date],
  ISNULL(SS.Firstname, '') + ' ' + ISNULL(SS.Surname, '') AS [User],
  ISNULL(SS.StaffNum, '') AS [Staff No.],
  ISNULL(LS.Value, '') AS [Staff Division],
  ISNULL(T.HoursDone, 0) AS [Hours Captured],
  dbo.fnFormatNumber(ISNULL(MRR.RateAmount, 0)) AS [Rate Amount],
  dbo.fnFormatNumber((ISNULL(T.HoursDone, 0) * ISNULL(MRC.RateAmount, 0))) AS [Total Cost to Company Rate],
  dbo.fnFormatNumber((ISNULL(T.HoursDone, 0) * ISNULL(MRR.RateAmount, 0))) AS [Total Rate],
  dbo.fnFormatNumber(((ISNULL(T.HoursDone, 0) * ISNULL(MRR.RateAmount, 0))) - ((ISNULL(T.HoursDone, 0) * ISNULL(MRC.RateAmount, 0)))) AS [Total Rate Vs Cost to Company],
  dbo.fnFormatNumber( ISNULL(T.HoursDone, 0) * ISNULL(MRC.RateAmount, 0)) AS [Total Cost to Company Billable],
  dbo.fnFormatNumber( ISNULL(T.HoursDone, 0) * ISNULL(MRR.RateAmount, 0)) AS [Total Billable],
  dbo.fnFormatNumber(( ISNULL(T.HoursDone, 0) * ISNULL(MRR.RateAmount, 0)) - ( ISNULL(T.HoursDone, 0) * ISNULL(MRC.RateAmount, 0))) AS [Total Billable VS Total Cost to Company Billable],
  CONVERT(VARCHAR, CAST(ISNULL(SS.ProvRate, 0) AS MONEY), 1) AS [Staff Daily Rate],
  CONVERT(VARCHAR, CAST(ISNULL(SS.CosttoCompany, 0) AS MONEY), 1) AS [Cost to Company],
  DAPPT.[Subject] AS [Subject],
  T.ProjectStatus AS [Notes],
  CASE (ISNULL(T.NeedInvoice, 0))
    WHEN 0 THEN 'No'
    ELSE 'Yes'
  END AS [Billable],
  CASE ISNULL(T.Declined, 0)
    WHEN 0 THEN 'No'
    ELSE 'Yes'
  END AS [Declined],
  CASE
    WHEN ISNULL(T.Declined, 0) = 0 AND
      ISNULL(T.Approved, 0) = 0 THEN 'No'
    ELSE 'Yes'
  END AS [Processed],
  CASE (ISNULL(T.Billed, 0))
              WHEN 0 THEN 'No'
              ELSE 'Yes'
            END AS [Billed],
  L.Value AS [Task Type],
  ISNULL(LEFT('00000000', 8 - LEN(T.InvoiceNo)) + CONVERT(VARCHAR, T.InvoiceNo), 'None') AS [Invoice No],
  T.CapturedDate AS [Initial Date Captured],
  [CALI].[Sub Task] AS [Sub Task],
  LApptStat.Value AS [Timesheet Status],
  ISNULL(T.GeneralDescription, '') AS [Ref No.]
FROM
    (   
        --Timesheets not yet authorised
        SELECT  convert(varchar,T.DevApptID) + '#' +  convert(varchar(50),newid()) as [ID],
        T.DeveloperID, T.DevApptID, DA.ProjectID, DA.ModuleID,  T.TimesheetDate,  [T].[HoursDone],
        DA.EntityID, T.ProjectStatus, T.Declined, DA.approved, T.Billed, DA.InvoiceNo, T.CapturedDate, DA.NeedInvoice, DA.GeneralDescription 
        FROM Timesheet T
        LEFT JOIN DevAppointment DA 
            ON DA.DevApptID = T.DevApptID
        WHERE NOT EXISTS (SELECT isnull(TimesheetBilling.TimesheetID,0) FROM TimesheetBilling WHERE TimesheetBilling.TimesheetID = T.TimesheetID)
        AND convert(varchar,T.timesheetdate,111) BETWEEN convert(varchar,@Sdate,111) AND convert(varchar,@Edate,111) 
        --{where2}
        
        UNION ALL
        
        --Timesheets already authorised
        SELECT   convert(varchar,T.DevApptID) + '#' +  convert(varchar(50),newid()) as [ID],
        TB.UserID as [DeveloperID], T.DevApptID, T.ProjectID, T.ModuleID,  T.TimesheetDate, TB.TotalHours as [HoursDone],
        T.EntityID, TB.Notes as [ProjectStatus], T.Declined, T.Approved, T.Billed, T.InvoiceNo, T.CapturedDate, T.NeedInvoice, TB.ClientRef
        FROM TimesheetBilling TB
        LEFT JOIN Timesheet T
        ON TB.TimesheetID = T.TimesheetID
     
    ) T
LEFT JOIN Projects P
  ON P.ProjectID = T.ProjectID
LEFT JOIN ProjectManagers PM 
    ON PM.ProjectID = P.ProjectID
LEFT JOIN Entity E
  ON E.EntityID = P.EntityID
LEFT JOIN EntityContact EC
  ON EC.EntityContactID = P.EntityContactID
LEFT JOIN Modules M
  ON M.ModuleID = T.ModuleID
LEFT JOIN Lookup LModStatus
  ON LModStatus.LookupID = M.[Status]
LEFT JOIN Users
  ON Users.UserID = T.DeveloperID
LEFT JOIN (SELECT StaffID, SupplierID, DepartmentID, JobDepartment,Firstname, Surname,StaffNum,ProvRate,CostToCompany FROM Staff) SS
  ON SS.StaffID = Users.StaffID
LEFT JOIN DevAppointment DAPPT
  ON DAPPT.DevApptID = T.DevApptID
LEFT JOIN ( SELECT  LookupID,  Class,  Value FROM Lookup WHERE Class LIKE 'DevApptStatus')LApptStat 
  ON LApptStat.LookupID = DAPPT.DevApptStatus
LEFT JOIN Lookup L
  ON L.LookupID = DAPPT.TASKTYPEID
LEFT JOIN Entity SE
  ON SS.SupplierID = SE.EntityID
LEFT JOIN Lookup LS
  ON SS.Departmentid = LS.LookupID
LEFT JOIN (SELECT  ModuleID,  MAX(FName) AS [Sub Task] FROM ClientActivityListItem GROUP BY ModuleID ) CALI
  ON T.ModuleID = CALI.ModuleID
LEFT JOIN Lookup PT 
  ON PT.LookupID=P.projectTypeID
LEFT JOIN Lookup JobDept
  ON JobDept.LookupID = SS.JobDepartment
LEFT JOIN (SELECT  RCA.ModuleID,  RCA.ConsultantID,  RCA.ProjectID,  RCA.RateAmount FROM RateCardAmount RCA
            LEFT JOIN Projects P1 
                ON P1.ProjectID = RCA.ProjectID 
            WHERE ISNULL(RCA.IsCostToCompany, 0) = 0 AND GETDATE() BETWEEN P1.DateStart AND P1.DateEnd) MRR
  ON MRR.ModuleID = ISNULL(M.ModuleID, 0) AND MRR.ConsultantID = SS.StaffID  AND P.ProjectID = MRR.ProjectID
LEFT JOIN (SELECT  RCA.ModuleID,  RCA.ConsultantID,  RCA.ProjectID,  RCA.RateAmount FROM RateCardAmount RCA
            LEFT JOIN Projects P1 
                ON P1.ProjectID = RCA.ProjectID
            WHERE ISNULL(RCA.IsCostToCompany, 0) = 1 AND GETDATE() BETWEEN P1.DateStart AND P1.DateEnd) MRC
  ON MRC.ModuleID = ISNULL(M.ModuleID, 0) AND MRC.ConsultantID = SS.StaffID AND P.ProjectID = MRC.ProjectID
  where convert(varchar,T.timesheetdate,111) BETWEEN convert(varchar,@Sdate,111) AND convert(varchar,@Edate,111) and  (E.EntityID= @EID)
  
  --ORDER BY   T.TimesheetDate

--exec DailyTimesheet_Reports '11/10/2015','11/11/2015' ,1473
GO