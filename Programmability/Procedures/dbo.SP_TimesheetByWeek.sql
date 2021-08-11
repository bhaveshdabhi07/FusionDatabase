SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_TimesheetByWeek] 
(@PeriodStart DateTime, @PeriodEnd DateTime, @EntityID int, @ProjectID int, @UserIDArray varchar(8000), @ApproverID int)

AS
BEGIN

--SET ANSI_NULLS ON
--SET ANSI_PADDING ON
--SET ANSI_WARNINGS ON
SET ARITHABORT ON
--SET CONCAT_NULL_YIELDS_NULL ON
SET NUMERIC_ROUNDABORT OFF
--SET QUOTED_IDENTIFIER ON

SELECT 
CASE WHEN sum([AuthorisedStatusCount]) > 0 AND sum([OpenStatusCount]) = 0 AND sum([PostedStatusCount]) = 0 AND sum([DeclinedStatusCount]) = 0 AND sum([InvoicedStatusCount]) = 0 AND sum([BillableStatusCount]) = 0 THEN 'Authorised' ELSE
CASE WHEN sum([AuthorisedStatusCount]) = 0 AND sum([OpenStatusCount]) > 0 AND sum([PostedStatusCount]) = 0 AND sum([DeclinedStatusCount]) = 0 AND sum([InvoicedStatusCount]) = 0 AND sum([BillableStatusCount]) = 0 THEN 'Open' ELSE
CASE WHEN sum([AuthorisedStatusCount]) = 0 AND sum([OpenStatusCount]) = 0 AND sum([PostedStatusCount]) > 0 AND sum([DeclinedStatusCount]) = 0 AND sum([InvoicedStatusCount]) = 0 AND sum([BillableStatusCount]) = 0 THEN 'Posted' ELSE
CASE WHEN sum([DeclinedStatusCount]) > 0 AND sum([AuthorisedStatusCount]) = 0 AND sum([OpenStatusCount]) = 0 AND sum([PostedStatusCount]) = 0 AND sum([InvoicedStatusCount]) = 0 AND sum([BillableStatusCount]) = 0  THEN 'Declined' ELSE
CASE WHEN sum([InvoicedStatusCount]) > 0 AND sum([AuthorisedStatusCount]) = 0 AND sum([OpenStatusCount]) = 0 AND sum([PostedStatusCount]) = 0 AND sum([DeclinedStatusCount]) = 0 AND sum([BillableStatusCount]) = 0  THEN 'Invoiced' ELSE
CASE WHEN sum([BillableStatusCount]) > 0 AND sum([AuthorisedStatusCount]) = 0 AND sum([OpenStatusCount]) = 0 AND sum([PostedStatusCount]) = 0 AND sum([DeclinedStatusCount]) = 0 AND sum([InvoicedStatusCount]) = 0 THEN 'Billable' ELSE
'Incomplete' END END END END END END as ProjectStatus, 
[User Name] as UserName,
[UserID],
[Employee Type] as EmployeesStatus,
[Period Start] as StartDate,
[Period End] as EndDate,
convert(varchar,day([Period Start])) + '-' + CASE Month([Period Start]) WHEN 1 THEN 'Jan' WHEN 2 THEN 'Feb' WHEN 3 THEN 'Mar' WHEN 4 THEN 'Apr' WHEN 5 THEN 'Mar' WHEN 6 THEN 'Jun' WHEN 7 THEN 'Jul' WHEN 8 THEN 'Aug' WHEN 9 THEN 'Sep' WHEN 10 THEN 'Oct' WHEN 11 THEN 'Nov' WHEN 12 THEN 'Dec' END
+ ' to ' +
convert(varchar,day([Period End])) + '-' + CASE Month([Period End]) WHEN 1 THEN 'Jan' WHEN 2 THEN 'Feb' WHEN 3 THEN 'Mar' WHEN 4 THEN 'Apr' WHEN 5 THEN 'Mar' WHEN 6 THEN 'Jun' WHEN 7 THEN 'Jul' WHEN 8 THEN 'Aug' WHEN 9 THEN 'Sep' WHEN 10 THEN 'Oct' WHEN 11 THEN 'Nov' WHEN 12 THEN 'Dec' END as Period,
sum([Total Time]) as HoursDone,
sum([Billable]) as BillableHrs,
sum([Non-Billable]) as NonBillableHrs, 
sum([Annual Leave]) as Annual,
sum([Sick Leave]) as Sick,
sum([Public Holiday Leave]) as PublicHolidayLeave,
sum([Other Leave]) as OtherLeaves,
null as ClientHours,
replace(rtrim(isnull(CASE WHEN sum([AuthorisedStatusCount]) > 0 THEN 'Authorised ' END,'')  +  isnull(CASE WHEN sum([OpenStatusCount]) > 0 THEN 'Open ' END, '') + isnull(CASE  WHEN sum([PostedStatusCount]) > 0 THEN 'Posted' END,'') + isnull(CASE  WHEN sum([DeclinedStatusCount]) > 0 THEN 'Declined' END,'') + isnull(CASE  WHEN sum([InvoicedStatusCount]) > 0 THEN 'Invoiced' END,'') + isnull(CASE  WHEN sum([BillableStatusCount]) > 0 THEN 'Billable' END,'')), ' ' ,', ') as [StatusArray]
FROM (
                                SELECT distinct
                                T.TimesheetID,
                                T.DeveloperID as [UserID],
                                isnull(U.Firstname,'') + ' ' + isnull(U.Surname,'') as [User Name],
                                convert(varchar,CASE WHEN datepart(dw,TimesheetDate) = 2 THEN  TimesheetDate ELSE  CASE WHEN datepart(dw,TimesheetDate) = 1 THEN DateAdd(d,-6,TimesheetDate) ELSE DateAdd(d,2-datepart(dw,TimesheetDate),TimesheetDate)  END END,111) as [Period Start],
                                convert(varchar,CASE WHEN datepart(dw,TimesheetDate) > 1 THEN DateAdd(d,8- datepart(dw,TimesheetDate),TimesheetDate) ELSE  TimesheetDate  END,1) as [Period End],
                                CASE WHEN isnull(S.IsContractor,0) = 1 THEN 'Contractor' ELSE 'Permanent' END as [Employee Type],
                                isnull(HoursDone,0) as [Total Time],
                                CASE WHEN isnull(T.NeedInvoice,isnull(P.BillingStatusID,0)) = 0 THEN isnull(HoursDone,0) ELSE 0 END as [Billable],
                                CASE WHEN isnull(T.NeedInvoice,isnull(P.BillingStatusID,0)) <> 0 THEN isnull(HoursDone,0) ELSE 0 END as [Non-Billable],
                                CASE WHEN LTRC.Value like '%Leave%' AND M.ModuleName like '%Ann%' THEN isnull(HoursDone,0) ELSE 0 END as [Annual Leave],
                                CASE WHEN LTRC.Value like '%Leave%' AND M.ModuleName like '%Sick%' THEN isnull(HoursDone,0) ELSE 0 END as [Sick Leave],
                                CASE WHEN LTRC.Value like '%Leave%' AND M.ModuleName like '%holiday%' THEN isnull(HoursDone,0) ELSE 0 END as [Public Holiday Leave],
                                CASE WHEN LTRC.Value like '%Leave%' AND M.ModuleName not like '%Ann%' AND  M.ModuleName not like '%Sick%'  AND  M.ModuleName not like '%Holiday%'  THEN isnull(HoursDone,0) ELSE 0 END as [Other Leave],
                                CASE WHEN isnull(DAS.Value,'Open') Like '%Open%' THEN 1 ELSE 0 END as [OpenStatusCount],
                                CASE WHEN isnull(DAS.Value,'Open') Like '%Auth%' THEN 1 ELSE 0 END as [AuthorisedStatusCount],
                                CASE WHEN isnull(DAS.Value,'Open') Like '%Post%' THEN 1 ELSE 0 END as [PostedStatusCount],
CASE WHEN isnull(DAS.Value,'Open') Like '%Decl%' THEN 1 ELSE 0 END as [DeclinedStatusCount],
                                CASE WHEN isnull(DAS.Value,'Open') Like '%Invo%' THEN 1 ELSE 0 END as [InvoicedStatusCount],
                                CASE WHEN isnull(DAS.Value,'Open') Like '%Bill%' THEN 1 ELSE 0 END as [BillableStatusCount]
                                FROM Timesheet T
                                LEFT JOIN (SELECT ProjectID, BillingStatusID, ProjectNum,ProjectName FROM Projects) P
                                                ON T.ProjectID = P.ProjectID
                                LEFT JOIN (SELECT EntityID, Company, Accountnum FROM Entity) E
                                                ON T.EntityID = E.EntityID
                                LEFT JOIN (SELECT UserID, FirstName, Surname,StaffID From Users) U
                                                ON T.DeveloperID = U.UserID
                                LEFT JOIN (SELECT StaffID, IsActive, IsContractor FROM Staff) S
                                                ON U.StaffID = S.StaffID
                                LEFT JOIN (SELECT ModuleID, ModuleName,TimesheetReportCatID FROM Modules) M
                                                ON T.ModuleID = M.ModuleID
                                LEFT JOIN (SELECT * FROM Lookup where class like 'TimesheetReportCat') LTRC
                                                ON M.TimesheetReportCatID = LTRC.LookupID
                                LEFT JOIN (SELECT DevApptID, DevApptStatus FROM DevAppointment) DA
                                                ON T.DevApptID = DA.DevApptID
                                LEFT JOIN (SELECT * FROM lookup where class like 'DevApptStatus') DAS
                                                ON DA.DevApptStatus = DAS.LookupID
                                LEFT JOIN (SELECT distinct UserID, ForUserID as [ApproverID]  FROM OnlineTimesheetApproval) OTA
                                             ON T.DeveloperID = OTA.UserID
                                WHERE 
                                (T.TimesheetDate between @PeriodStart AND @PeriodEnd)
                                AND
                                (T.ProjectID = @ProjectID OR @ProjectID = 0)
                                AND
                                (T.EntityID = @EntityID OR @EntityID = 0)
                                AND
                                (OTA.UserID = @ApproverID OR @ApproverID = 0)
                                AND
T.DeveloperID in (select UserID from Users where UserID in (SELECT 
                                Split.a.value('.', 'VARCHAR(100)') AS CVS  
                                FROM  
                                (
                                 SELECT CAST ('<M>' + REPLACE(@UserIDArray, ',', '</M><M>') + '</M>' AS XML) AS CVS 
                                ) AS A CROSS APPLY CVS.nodes ('/M') AS Split(a)))
                                --charindex( (convert(varchar,T.DeveloperID) + ','), @UserIDArray + ',',0) > 0                            
                                ) AA
GROUP BY [User Name],[UserID],[Employee Type], [Period Start], [Period End]
ORDER BY [User Name],[Period Start]

END
GO