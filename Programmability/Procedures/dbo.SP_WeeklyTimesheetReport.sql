SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE procedure [dbo].[SP_WeeklyTimesheetReport]
(
@FirstDate Datetime=null,
@LastDate Datetime=null,
@isAdmin bit,
@isApprover bit=null,
@RestrictView bit=null,
@UserID int=null,
@StaffID int=null,
@ProjectID int = null
)
AS
----Created by		:	Bhavesh Dabhi
----Created date		:	2020/03/30 09:30
----Last modified by	:	Bhavesh Dabhi
----Last modified		:	2020/05/14
----Comments			:	Resolved the issue of overtime calculation


--DECLARE @FirstDate datetime='2020-05-01 00:00:00'
--DECLARE @LastDate datetime='2020-05-07 00:00:00'
--DECLARE @isAdmin bit =1
--DECLARE @isApprover bit =0
--DECLARE @RestrictView bit =0
--DECLARE @UserID int =1
--DECLARE @StaffID int =1

SET NOCOUNT ON 
 
--Create a temp table for final select query:
IF OBJECT_ID('tempdb..#TSCalendar') IS NOT NULL
    DROP TABLE #TSCalendar

CREATE TABLE #TSCalendar
(
[DeveloperID] int,
[UserName] varchar(1000),
[ProjectID] int,
[ProjectName] varchar(1000),
[isContract] bit
)

--Add Timesheets
INSERT INTO #TSCalendar (DeveloperID, UserName,isContract)
SELECT 
U.UserID as [DeveloperID] ,
isnull(S.Firstname ,'') + ' ' + isnull(S.Surname,'') as [UserName],
S.isContract
FROM Users U
LEFT JOIN (SELECT StaffID, Firstname, Surname, IsActive,LeaveProfileID,isContract FROM Staff) S
	ON U.StaffID = S.StaffID 
GROUP BY U.UserID,S.Firstname,S.Surname,S.isContract

SELECT 
[DeveloperID],
[UserName],
DA.ProjectID,
DA.ProjectName,
isnull(DA.TSHrs,0) - 
(CASE WHEN isnull(DA.TSHrs,0) -  isnull(DA.TSTimeOffHrs,0) - isnull(DA.TSTravelHrs,0)  >  isnull(DA.Hrs,0) AND  isnull(T.isContract,0) = 0 THEN
			isnull(DA.TSHrs,0) - isnull(DA.TSTimeOffHrs ,0)- isnull(DA.TSTravelHrs  ,0) - isnull(DA.Hrs,0)
		ELSE
			0
		END)
- isnull(DA.TSTimeOffHrs,0) -isnull(DA.TSTravelHrs,0) as TotalHours,

CASE WHEN @ProjectID IS NULL THEN OvertimeHours
ELSE 
(CASE WHEN isnull(DA.TSHrs,0) -  isnull(DA.TSTimeOffHrs,0) - isnull(DA.TSTravelHrs,0)  >  isnull(DA.Hrs,0) AND  isnull(T.isContract,0) = 0 THEN
	isnull(DA.TSHrs,0) - isnull(DA.TSTimeOffHrs ,0)- isnull(DA.TSTravelHrs  ,0) - isnull(DA.Hrs,0)
ELSE
	0
END)
END
  as [OvertimeHours]
FROM #TSCalendar T
JOIN (SELECT T.UserID, 
			T.ProjectID,
			T.ProjectName,
			round(sum(isnull(TSHours,0)),2) as [TSHrs],
			round(sum(CASE WHEN T.BillingStatusID = 0 THEN isnull(TSHours,0) ELSE 0 END),2) as [TSBillableHrs],
			round(sum(CASE WHEN T.BillingStatusID <> 0 THEN isnull(TSHours,0) ELSE 0 END),2) as [TSNonBillableHrs],
			round(sum(CASE WHEN T.[ModuleReportType] Like '%Leave%' THEN isnull(TSHours,0) ELSE 0 END),2) as [TSTimeOffHrs],
			round(sum(CASE WHEN T.[ModuleReportType] Like '%Travel%' THEN isnull(TSHours,0) ELSE 0 END),2) as [TSTravelHrs],
			ROUND(Sum(CASE WHEN T.BillingStatus LIKE '%Overtime%' THEN ISNULL(TSHours,0) ELSE 0 END),2) as [OvertimeHours],
			round(sum(T.Hrs),2) as [Hrs]
			FROM (		
					--Timesheets not yet authorised
					SELECT 
					T1.DeveloperID as [UserID], 
					T1.ProjectID,
					P.ProjectName, 
					T1.ModuleID, 
					T1.DevApptID, 
					T1.Timesheetdate,
					isnull(HoursDone,0) as [TSHours], 
					isnull(NeedInvoice,0) as [BillingStatusID],
					BIL.Value as [BillingStatus],
					MTRC.Value as [ModuleReportType],
					ISNULL(LPD.HoursPerDay,8) as Hrs
					FROM Timesheet T1  
					LEFT JOIN (SELECT LookupID, Value FROM Lookup WHERE Class LIKE 'Billing Status' 
					UNION ALL SELECT 0, 'Billable'  
					UNION ALL SELECT 1, 'Non-Billable'  
					UNION ALL SELECT 2, 'In Progress'  
					UNION ALL SELECT 3, 'Overtime'  
					UNION ALL SELECT 4, 'Non-Billable, No Cost') BIL
					ON T1.NeedInvoice = BIL.LookupID
					LEFT JOIN (SELECT ModuleID, [Status], TimesheetReportCatID FROM Modules) M
						ON M.ModuleID = T1.ModuleID
					LEFT JOIN Lookup MTRC
						ON M.TimesheetReportCatID = MTRC.LookupID
						LEFT JOIN (SELECT ProjectID, ProjectName FROM Projects) P
						ON T1.ProjectID = P.ProjectID
					LEFT JOIN Users U ON T1.DeveloperID = U.UserID
					LEFT JOIN (SELECT StaffID, Firstname, Surname, IsActive,LeaveProfileID,isContract FROM Staff) S
						ON U.StaffID = S.StaffID 
					LEFT JOIN (SELECT LeavedefaultID, HoursPerDay, WorkDays FROM LeaveProfileDetails) LPD
						ON isnull(S.LeaveProfileID,0) = isnull(LPD.LeavedefaultID,0)
					WHERE ISNULL(T1.TimesheetID, 0) NOT IN (SELECT ISNULL(TimesheetID, 0)  FROM TimesheetBilling)
					AND T1.Timesheetdate BETWEEN @FirstDate AND @LastDate
					AND (@ProjectID IS NULL OR P.ProjectID = @ProjectID)
							
					UNION ALL
											
					--Timesheets already authorised
					SELECT 
					TB.UserID, 
					TB.ProjectID,
					P.ProjectName, 
					TB.ModuleID, 
					T.DevApptID,
					TB.Timesheetdate,
					isnull(TB.TotalHours,0) as [TSHours], 
					isnull([BillingStatusID],0) as [BillingStatusID], 
					BIL.Value as [BillingStatus],
					MTRC.Value as [ModuleReportType],
					ISNULL(LPD.HoursPerDay,8) as Hrs
					FROM TimesheetBilling TB
					LEFT JOIN (SELECT LookupID, Value FROM Lookup WHERE Class LIKE 'Billing Status' 
					UNION ALL SELECT 0, 'Billable'  
					UNION ALL SELECT 1, 'Non-Billable'  
					UNION ALL SELECT 2, 'In Progress'  
					UNION ALL SELECT 3, 'Overtime'  
					UNION ALL SELECT 4, 'Non-Billable, No Cost') BIL
					ON TB.BillingStatusID = BIL.LookupID
					LEFT JOIN (SELECT ModuleID, [Status], TimesheetReportCatID FROM Modules) M
						ON M.ModuleID = TB.ModuleID
					LEFT JOIN Lookup MTRC
						ON M.TimesheetReportCatID = MTRC.LookupID
					LEFT JOIN (SELECT TimesheetID, DevApptID,ProjectID,DeveloperID FROM Timesheet) T ON TB.TimesheetID = T.TimesheetID
					LEFT JOIN (SELECT ProjectID, ProjectName FROM Projects) P
						ON T.ProjectID = P.ProjectID 
					LEFT JOIN Users U ON T.DeveloperID = U.UserID
					LEFT JOIN (SELECT StaffID, Firstname, Surname, IsActive,LeaveProfileID,isContract FROM Staff) S
						ON U.StaffID = S.StaffID 
					LEFT JOIN (SELECT LeavedefaultID, HoursPerDay, WorkDays FROM LeaveProfileDetails) LPD
						ON isnull(S.LeaveProfileID,0) = isnull(LPD.LeavedefaultID,0)
					WHERE 	TB.Timesheetdate BETWEEN @FirstDate AND @LastDate
					AND (@ProjectID IS NULL OR P.ProjectID = @ProjectID)
				) T
			GROUP BY T.UserID,T.ProjectID,T.ProjectName
	) DA
	ON isnull(DA.UserId,0) = isnull(T.DeveloperID,0)
 

DROP TABLE #TSCalendar

SET NOCOUNT OFF
GO