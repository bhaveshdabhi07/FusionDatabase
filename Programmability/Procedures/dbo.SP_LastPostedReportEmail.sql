SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
--USE [CRM_Fusion_47]
--GO
--/****** Object:  StoredProcedure [dbo].[SP_ClaimReportEmail]    Script Date: 05/05/2016 07:51:26 ******/
--SET ANSI_NULLS ON
--GO
--SET QUOTED_IDENTIFIER ON
--GO

Create PROCEDURE [dbo].[SP_LastPostedReportEmail] as
--select * from ClaimReport
Insert into  LastPostedReport
(
Approval,
DateCreated

)


SELECT Distinct
FORUser
,Getdate()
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
       
        
)A

GROUP BY A.StaffID, A.Department, A.[Resource Type], A.[Staff Number], A.[Resource Name], A.Email, A.Tel, A.Cell,FORUser
HAVING (
        CASE WHEN DATENAME(dw, getdate()) = 'Sunday' THEN MAX(A.[TimesheetDate]) END < DATEADD(dd, -2, getdate())
            OR 
        CASE WHEN DATENAME(dw, getdate()) = 'Saturday' THEN MAX(A.[TimesheetDate]) END < DATEADD(dd, -1, getdate())
            OR 
        CASE WHEN DATENAME(dw, getdate()) <> 'Saturday' AND DATENAME(dw, getdate()) <> 'Sunday' THEN MAX(A.[TimesheetDate]) END < getdate()
        
        )
GO