SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Proc [dbo].[SP_PostedTime]
@UserID AS Integer
as 

SELECT   Distinct top 100 percent
 ISNULL(LProjectBusUnit.Value,'') AS [Business Unit],
 
 (
 select Top 1 Max( CONVERT(VARCHAR,TimesheetDate,111)) from timesheet T
   LEFT JOIN  (SELECT DevapptID, DevApptStatus, [Date],[EndDate],Notes,[Subject],GeneralDescription, TaskTypeID FROM DevAppointment) DA
            ON DA.DevApptID = T.DevApptID
LEFT JOIN Lookup LApptStat
ON DA.DevApptStatus = LApptStat.LookupID 
left join users sED on SED.Userid=T.DeveloperID
LEFT JOIN OnlineTimesheetApproval LO ON LO.UserID = SED.UserID  and LO.Userid=T.DeveloperID
LEFT JOIN Users SM ON LO.ForUserID = SM.UserID 
LEFT JOIN Staff SMD ON SMD.StaffID = SM.StaffID 
 WHERE   LApptStat.Value like '%Authorised%' 
 and Lo.ForuserID =@UserID
 Group by T.TimesheetDate
 order by TimesheetDate desc
) AS [Last Date Authorised],
 
 CASE
            WHEN ISNULL(SS.ispermanent, 0) = 1 THEN 'Full Time'
            WHEN ISNULL(SS.isContract, 0) = 1 THEN 'Contract'
            ELSE 'Contract'
        END AS [Resource Type],
 ISNULL(SS.Firstname, '') + ' ' + ISNULL(SS.Surname, '') AS [Resource Name],
 ISNULL(SS.StaffNum, '') AS [Staff No.],
 SS.BusinessEmail AS [Email],
        SS.BusCell AS [Tel],
        SS.Cell AS [Cell],
 LApptStat.Value AS [Timesheet Status]

 
FROM
    (   
        --Timesheets not yet authorised
        SELECT DA.DevApptID, T.TimesheetDate, T.DeveloperID, ProjectID, ModuleID,DevApptStatus,[Date],EndDate,EntityID,Notes,
        [Subject],DA.GeneralDescription, null as [OverrideRate], 
        isnull(T.NeedInvoice,0) as [BillingStatusID], 1 as [LineStatusID],  T.HoursDone, T.Declined, T.Approved, T.Billed, 
        DA.TaskTypeID, Null as [LineID], T.CapturedDate
        FROM Timesheet T
        LEFT JOIN  (SELECT DevapptID, DevApptStatus, [Date],[EndDate],Notes,[Subject],GeneralDescription, TaskTypeID FROM DevAppointment) DA
            ON DA.DevApptID = T.DevApptID
        WHERE isnull(T.TimesheetID,0) NOT in (SELECT TimesheetID FROM TimesheetBilling)

        UNION ALL
        --Timesheets already authorised
        SELECT T.DevapptID, TB.TimesheetDate, UserID, ProjectID, ModuleID, DevApptStatus, Timesheetdate, 
        dateadd(n,TotalHours * 60.00 ,Timesheetdate),EntityID, Notes, [Subject], ClientRef , OverrideRate,
        isnull(BillingStatusID,0),isnull(LineStatusID,1), TB.TotalHours, T.Declined, T.Approved, T.Billed,
        DA.TaskTypeID, CASE WHEN isnull(TB.DocType,'Invoice') = 'Invoice' THEN TB.LineID ELSE null END as [LineID],
        T.CapturedDate
        FROM TimesheetBilling TB
        LEFT JOIN (SELECT TimesheetID, DevapptID,Declined,Approved, Billed, CapturedDate FROM Timesheet) T
        ON TB.TimesheetID = T.TimesheetID
        LEFT JOIN (SELECT DevApptID, TaskTypeID,DevApptStatus  FROM DevAppointment) DA
        ON T.DevApptID = DA.DevApptID
    ) T
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
  ON U.UserID = T.DeveloperID
LEFT JOIN (SELECT * FROM Staff) SS
  ON U.StaffID = SS.StaffID
LEFT JOIN (SELECT EntityID, Company, AccountNum FROM Entity) SE
  ON SS.SupplierID = SE.EntityID
LEFT JOIN (SELECT EntityID, Company, AccountNum FROM Entity) E
    ON T.EntityID = E.EntityID
LEFT JOIN (SELECT ProjectID, DivID, JobDepartmentID,ProjectReportCategoryID, ProjectNum, ProjectName, ProjectTypeID,ControllerID  FROM Projects) P
    ON T.ProjectID = P.ProjectID
--LEFT JOIN (SELECT * FROM ProjectManagers) PM
--  ON P.ProjectID =PM.ProjectID
LEFT JOIN (SELECT * FROM Modules) M
    ON T.ModuleID = M.ModuleID
LEFT JOIN (SELECT SL.StaffID, SL.ChangedToDeptID, SL.EffectiveDate as [FromDate], isnull(min(SLi.EffectiveDate),'9999/12/31' )  as [ToDate]
            FROM Staff_Log SL
            LEFT JOIN (SELECT * FROM Staff_Log) SLi
            ON SL.StaffID = SLi.StaffID AND Sli.EffectiveDate > SL.EffectiveDate
            GROUP BY SL.StaffID, SL.ChangedToDeptID, SL.EffectiveDate
            )   SL
    ON SS.StaffID= SL.StaffID AND T.[Date] BETWEEN convert(varchar,SL.FromDate,111) AND convert(varchar,SL.ToDate,111)
LEFT JOIN (SELECT LookupID, Value FROM Lookup WHERE Class LIKE 'Billing Status' 
             UNION ALL SELECT 0, 'Billable' 
             UNION ALL SELECT 1, 'Non-Billable'
             UNION ALL SELECT 2, 'In Progress'
             UNION ALL SELECT 3, 'Overtime'  ) LBillingStatus
  ON  T.BillingStatusID = LBillingStatus.LookupID 
LEFT JOIN (SELECT LineID, DocID FROM DEBTOR_DETAIL ) DD
    ON T.LineID = DD.LineID
LEFT JOIN (SELECT DocID, DocNo FROM DEBTOR_MASTER) DM
    ON DD.DocID = DM.DocID
LEFT JOIN (SELECT ModuleID,MAX(ClientActivityListItemID) as [LatestActivityID] FROM ClientActivityListItem Group By ModuleID ) CAL
    ON T.ModuleID = CAL.ModuleID
LEFT JOIN (SELECT ClientActivityListItemID, FName AS [Sub Task]  FROM ClientActivityListItem) CALI
    ON CAL.[LatestActivityID] = CALI.ClientActivityListItemID
LEFT JOIN (SELECT  StaffID, Isnull(FirstName,'') + ' ' + isnull(Surname,'') As [Quality Controller ] FROM Staff) SQ
    ON P.ControllerID = SQ.StaffID 
LEFT JOIN Lookup LApptStat
    ON T.DevApptStatus = LApptStat.LookupID 
LEFT JOIN Lookup LProjectDiv
    ON P.DivID = LProjectDiv.LookupID
LEFT JOIN Lookup LProjectBusUnit
    ON P.JobDepartmentID = LProjectBusUnit.LookupID
LEFT JOIN Lookup LProjectRepCat
    ON P.ProjectReportCategoryID = LProjectRepCat.LookupID
LEFT JOIN Lookup PT
    ON P.ProjectTypeID = PT.LookupID
LEFT JOIN Lookup LModStatus
    ON M.[Status] = LModStatus.LookupID
LEFT JOIN Lookup LS
    ON SS.DepartmentID = LS.LookupID
LEFT JOIN Lookup JobDept
    ON isnull(SL.ChangedToDeptID, SS.JobDepartment) = JobDept.LookupID
LEFT JOIN Lookup SRepCat
    ON SS.ProjectReportCategoryID = SRepCat.LookupID
LEFT JOIN Lookup LSJ
    ON SS.Position = LSJ.LookupID
LEFT JOIN Lookup L
  ON L.LookupID = T.TaskTypeID
left join users sED on SED.Userid=T.DeveloperID
LEFT JOIN OnlineTimesheetApproval LO ON LO.UserID = SED.UserID 
LEFT JOIN Users SM ON LO.ForUserID = SM.UserID 
LEFT JOIN Staff SMD ON SMD.StaffID = SM.StaffID 
 WHERE LO.ForUserID=@UserID and  LApptStat.Value like '%Posted%'
 Group by LProjectBusUnit.Value,SS.ispermanent,SS.isContract,SS.Firstname,SS.Surname,SS.StaffNum,SS.BusinessEmail,SS.BusCell,SS.Cell,LApptStat.Value
ORDER BY  ISNULL(LProjectBusUnit.Value,'') asc
GO