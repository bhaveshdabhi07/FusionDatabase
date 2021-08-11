SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create Proc [dbo].[SP_LastPosted_Report_Count]

@Date AS DATETIME,
@UserID AS Integer

as 

--declare @Date AS DATETIME
--declare @UserID AS Integer
--set @UserID=31
--set @Date='20160912'

select count(*) as [Total] from 
(
SELECT 
A.StaffID,
A.Department,
A.[Resource Type],
CASE
    WHEN MAX(A.TimesheetDate) = '' THEN ''
   WHEN DATENAME(dw, MAX(A.TimesheetDate)) = 'Saturday' THEN CONVERT(VARCHAR,DATEADD(DAY, 1, MAX(A.TimesheetDate)), 111)
     WHEN DATENAME(dw, MAX(A.TimesheetDate)) = 'Sunday' THEN CONVERT(VARCHAR,DATEADD(DAY, 2, MAX(A.TimesheetDate)), 111)
    WHEN DATENAME(dw, MAX(A.TimesheetDate)) = 'Friday' THEN CONVERT(VARCHAR,DATEADD(DAY, 0, MAX(A.TimesheetDate)), 111)
    WHEN DATENAME(dw, MAX(A.TimesheetDate)) = 'Thursday' THEN CONVERT(VARCHAR,DATEADD(DAY, 0, MAX(A.TimesheetDate)), 111)
    WHEN DATENAME(dw, MAX(A.TimesheetDate)) = 'Monday' THEN CONVERT(VARCHAR,DATEADD(DAY, 0, MAX(A.TimesheetDate)), 111)
      WHEN DATENAME(dw, MAX(A.TimesheetDate)) = 'Wednesday' THEN CONVERT(VARCHAR,DATEADD(DAY, 0, MAX(A.TimesheetDate)), 111)
        WHEN DATENAME(dw, MAX(A.TimesheetDate)) = 'Tuesday' THEN CONVERT(VARCHAR,DATEADD(DAY, 0, MAX(A.TimesheetDate)), 111)  ELSE CONVERT(VARCHAR, MAX(A.TimesheetDate), 111)
END AS [Last Posted Date],
A.[Staff Number],
A.[Resource Name],
A.Email,
A.Tel,
A.Cell
FROM (
        SELECT  
        SS.StaffID,
        LDept.Value AS [Department],
        CASE
            WHEN ISNULL(SS.ispermanent, 0) = 1 THEN 'Full Time'
            WHEN ISNULL(SS.isContract, 0) = 1 THEN 'Contract'
            ELSE 'Contract'
        END AS [Resource Type],
        CASE WHEN LApptStat.Value not like '%Open%' THEN convert(varchar,T.TimesheetDate,111) ELSE '' END AS [TimesheetDate],
        SS.StaffNum AS [Staff Number],
        ISNULL(SS.Firstname, '') + ' ' + ISNULL(SS.Surname, '') AS [Resource Name],
        SS.BusinessEmail AS [Email],
        SS.BusCell AS [Tel],
        SS.Cell AS [Cell],LO.ForUserID  as FORUser
        FROM Staff SS 
        LEFT JOIN Users
          ON SS.StaffID = Users.StaffID
        LEFT JOIN Timesheet T
            ON Users.UserID = T.DeveloperID
        LEFT JOIN DevAppointment DAppt
          ON T.DevApptID = DAppt.DevApptID 
        LEFT JOIN Lookup LDept
          ON LDept.LookupID = SS.JobDepartment
        LEFT JOIN Projects P
          ON P.ProjectID = T.ProjectID
        LEFT JOIN ProjectManagers PM ON PM.ProjectID = P.ProjectID
        LEFT JOIN Lookup JobDept
          ON JobDept.LookupID = P.ProjectID
        LEFT JOIN Entity E
          ON E.EntityID = P.EntityID
        LEFT JOIN EntityContact EC
          ON EC.EntityContactID = P.EntityContactID
        LEFT JOIN Modules M
          ON M.ModuleID = T.ModuleID
        LEFT JOIN Lookup LModStatus
          ON LModStatus.LookupID = M.[Status]
        LEFT JOIN Lookup LApptStat
          ON LApptStat.LookupID = DAPPT.DevApptStatus
        LEFT JOIN Lookup L
          ON L.LookupID = DAPPT.TASKTYPEID
        LEFT JOIN Entity SE
          ON SS.SupplierID = SE.EntityID
        LEFT JOIN Lookup LS
          ON SS.Departmentid = LS.LookupID
        LEFT JOIN (SELECT ModuleID,  MAX(FName) AS [Sub Task] FROM ClientActivityListItem GROUP BY ModuleID) CALI
          ON T.ModuleID = CALI.ModuleID
        LEFT JOIN Lookup PT
          ON PT.LookupID = P.projectTypeID
          
               left join users sED on SED.Userid=T.DeveloperID
LEFT JOIN OnlineTimesheetApproval LO ON LO.UserID = SED.UserID 
LEFT JOIN Users SM ON LO.ForUserID = SM.UserID 
LEFT JOIN Staff SMD ON SMD.StaffID = SM.StaffID 

         WHERE  ((ISNULL(DAPPT.DevApptID,0) <> 0) 
        AND (ISNULL(SS.doNotShowOnLastPostedTimesheetReport,0) <> 1) 
        AND (isnull(SS.IsActive,0) =1)
        AND Users.USerID is not null and isnull(SMD.IsonlineTimeshetApprove,0)=1)
        AND LO.ForUserID=@UserID
        
)A

--where DATEDIFF(DAY,cast(MAX(A.[TimesheetDate]) as date),@Date)>6
GROUP BY A.StaffID, A.Department, A.[Resource Type], A.[Staff Number], A.[Resource Name], A.Email, A.Tel, A.Cell,FORUser
HAVING (
        CASE WHEN DATENAME(dw, @Date) = 'Sunday' THEN MAX(A.[TimesheetDate]) END < DATEADD(dd, -2, @Date)
            OR 
        CASE WHEN DATENAME(dw, @Date) = 'Saturday' THEN MAX(A.[TimesheetDate]) END < DATEADD(dd, -1, @Date)
            OR 
        CASE WHEN DATENAME(dw, @Date) <> 'Saturday' AND DATENAME(dw, @Date) <> 'Sunday' THEN MAX(A.[TimesheetDate]) END < @Date
        
        )
--ORDER BY A.Department, A.[Resource Name]

	)P
	where datediff(DAY, cast(P.[Last Posted Date] as datetime), cast(@Date as datetime)) >6
--ORDER BY p.Department, p.[Resource Name]
GO