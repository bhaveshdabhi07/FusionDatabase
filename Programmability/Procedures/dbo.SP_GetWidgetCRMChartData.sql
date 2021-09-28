SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_GetWidgetCRMChartData] (
@UserID NVARCHAR(MAX),
@WidgetName varchar(5000),
@StartDate datetime,
@EndDate datetime,
@DivisionID NVARCHAR(MAX),
@BusinessUnit NVARCHAR(MAX),
@ReportCategoryID NVARCHAR(MAX),
@InterviewboardID int = null
)

-------------------------------------------------------
--Created By:  ?????
--Created Date: ?????
--Modified By: Freddy Schlechter
--Modified Date: 2021/06/10
--Comment:  Modified TicketExpiryDetails

AS
BEGIN
DECLARE @WonStatus int = (Select Convert(int,SettingValue) From SystemSetting Where SettingName = 'DEAL_WON_STATUS')

DECLARE @LostStatus int = (Select Convert(int,SettingValue) From SystemSetting Where SettingName = 'DEAL_LOST_STATUS')


IF(@WidgetName = 'DealStatusChart')
BEGIN
select l.Value as [name], CONVERT(decimal(18,2),COUNT(*)) as [y] from LeadDetails ld
JOIN Lookup l on ld.StatusID = l.LookupID
JOIN Users u on ld.SalesConsID = u.StaffID
Left Join UserReportCategories UR on U.USerID = UR.UserID
where ld.isDeal = 1 AND CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
AND CAST(DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,ld.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
group by ld.StatusID,l.Value
END
ELSE IF(@WidgetName = 'LeadStatusChart')
BEGIN
select l.Value as [name], CONVERT(decimal(18,2),COUNT(*)) as [y] from LeadDetails ld
JOIN Lookup l on ld.StatusID = l.LookupID
JOIN Users u on ld.SalesConsID = u.StaffID
Left Join UserReportCategories UR on U.USerID = UR.UserID
where ISNULL(ld.isDeal,0) = 0
AND CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
AND CAST(DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,ld.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
group by ld.StatusID,l.Value
END
ELSE IF(@WidgetName = 'QuoteStatusChart')
BEGIN
select qq.DocStatus as [name], CONVERT(decimal(18,2),COUNT(*)) as [y] from
(select * from COST_ESTIMATE_MASTER q where CharIndex(',' + convert(varchar,q.SalesRepID) +',' ,  ',' + @UserID + ',') > 0
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,q.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND CAST(q.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) AND q.DocID NOT IN
(select RevisedToDoc from COST_ESTIMATE_MASTER where RevisedToDoc is not null)) qq
group by qq.DocStatus
END
ELSE IF(@WidgetName = 'JobStatusChart')
BEGIN
select l.Value as [name], CONVERT(decimal(18,2),COUNT(*)) as [y]
from Projects p
JOIN Lookup l on p.ProjectStateID = l.LookupID
JOIN Users u on p.ProjectManagerID = u.StaffID
Left Join UserReportCategories UR on U.USerID = UR.UserID
where p.isJob = 1 AND CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
AND CAST(DateAdded AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,p.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,p.JobDepartmentID) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
group by p.ProjectStateID,l.Value
END
ELSE IF(@WidgetName = 'JobCompletedChart')
BEGIN
select ISNULL(U.FirstName,'') + ' ' + ISNULL(U.Surname,'') as [name], CONVERT(decimal(18,2),COUNT(*)) as [y] from Projects p
JOIN Lookup l on p.ProjectStateID = l.LookupID
JOIN Users u on p.ProjectManagerID = u.StaffID
Left Join UserReportCategories UR on U.USerID = UR.UserID
where p.isJob = 1 AND l.Value Like '%complete%' AND (@UserID IS NULL OR CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0)
AND CAST(DateAdded AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,p.JobDepartmentID) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,p.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
group by p.ProjectManagerID,u.FirstName,u.Surname
END
ELSE IF(@WidgetName = 'JobOverdueTable')
BEGIN
Select
ISNULL(P.ProjectNum,'') as [JobCode],
ISNULL(P.ProjectName,'') AS [JobName],
E.Company AS [ClientName],
CAST(P.DateAdded as date) as [DateCreated],
CAST(P.CustomerDueDate as date) as [DueDate]
From Projects P
Left Join Entity E
ON P.EntityID = E.EntityID
Left Join Users U
ON P.ProjectManagerID = U.StaffID
Left Join Lookup L
ON P.ProjectStateID = L.LookupID
Left Join UserReportCategories UR
ON U.USerID = UR.UserID
where p.isJob = 1 AND  (@UserID IS NULL OR CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,p.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,p.JobDepartmentID) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND L.Value NOT LIKE '%Complete%' AND P.CustomerDueDate < GetDate()
AND CAST(P.DateAdded AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
END
ELSE IF(@WidgetName = 'JobByManager')
BEGIN
Select
ISNULL(U.FirstName,'') + ' ' + ISNULL(U.Surname,'') as [name],
CONVERT(decimal(18,2),COUNT(*)) as [y]
From Projects P
Left Join Users U
ON P.ProjectManagerID = U.StaffID
Left Join UserReportCategories UR
ON U.USerID = UR.UserID
Where P.isJob = 1 AND P.ProjectManagerID IS NOT NULL
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,p.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,p.JobDepartmentID) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND CAST(P.DateAdded AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
Group By U.FirstName,U.Surname
END
ELSE IF(@WidgetName = 'QuoteTopClients')
BEGIN
Select TOP 5
Q.Company as [name],
CONVERT(Decimal(18,2),COUNT(*)) as [y]
From V_QUOTE_LIST Q
Left Join Users U
ON Q.CreatedBy = U.UserID
Left Join Staff s
ON U.StaffID = S.StaffID
Left Join (Select MAX(NewDocStatus) as DocStatus,MAX(DateChanged) as DateChanged, DocID From COST_ESTIMATE_STATUS_LOG Where NewDocStatus = 'Accepted' Group by DocID) CS
ON Q.DocID = CS.DocID
Left Join UserReportCategories UR
ON U.USerID = UR.UserID
Where CharIndex(',' + convert(varchar,Q.CreatedBy) +',' ,  ',' + @UserID + ',') > 0
AND CAST(CS.DateChanged AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,Q.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND Q.DocStatus = 'Accepted'
Group By Q.Company
Order By COUNT(*) DESC
END
ELSE IF(@WidgetName = 'QuoteTopConsultants')
BEGIN
Select TOP 5
Q.CFname + ' ' + Q.CSname as [name],
CONVERT(Decimal(18,2),Sum(Q.TotalExcl)) as [y]
From V_QUOTE_LIST Q
Left Join Users U
ON Q.CreatedBy = U.UserID
Left Join Staff s
ON U.StaffID = S.StaffID
Left Join (Select MAX(NewDocStatus) as DocStatus,MAX(DateChanged) as DateChanged, DocID From COST_ESTIMATE_STATUS_LOG Where NewDocStatus = 'Accepted' Group by DocID) CS
ON Q.DocID = CS.DocID
Left Join UserReportCategories UR
ON U.USerID = UR.UserID
Where CharIndex(',' + convert(varchar,Q.CreatedBy) +',' ,  ',' + @UserID + ',') > 0
AND CAST(CS.DateChanged AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,Q.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND Q.DocStatus = 'Accepted'
Group By Q.CFname,Q.CSname
Order By Sum(Q.TotalExcl) DESC
END
ELSE IF(@WidgetName = 'QuoteTopProducts')
BEGIN
Select TOP 5
AST.StockDescription as [name],
CONVERT(Decimal(18,2),SUM(QTY)) as [y]
From COST_ESTIMATE_DETAIL CD
Left Join COST_ESTIMATE_MASTER CM
ON CD.DocID = CM.DocID
Left Join AccStock AST
ON CD.StockID = AST.StockID
Left Join Users U
ON CM.CreatedBy = U.UserID
Left Join (Select MAX(NewDocStatus) as DocStatus,MAX(DateChanged) as DateChanged, DocID From COST_ESTIMATE_STATUS_LOG Where NewDocStatus = 'Accepted' Group by DocID) CS
ON CM.DocID = CS.DocID
Left Join Staff S
ON U.StaffID = S.StaffID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Where CharIndex(',' + convert(varchar,CM.CreatedBy) +',' ,  ',' + @UserID + ',') > 0
AND CAST(CS.DateChanged AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,CM.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND CM.DocStatus = 'Accepted'
Group By AST.StockDescription
Order By SUM(QTY) DESC
END
ELSE IF (@WidgetName = 'QuoteStatusValues')
BEGIN
Select
Q.DocStatus as [name],
CONVERT(Decimal(18,2),SUM(Q.TotalExcl)) as [y]
From V_QUOTE_LIST Q
Left Join Users U
ON Q.CreatedBy = U.UserID
Left Join Staff s
ON U.StaffID = S.StaffID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Where CharIndex(',' + convert(varchar,Q.CreatedBy) +',' ,  ',' + @UserID + ',') > 0
AND CAST(Q.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,Q.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
Group By Q.DocStatus
Order By SUM(Q.TotalExcl)
END
ELSE IF (@WidgetName = 'BillingStatuses')
BEGIN
Select
CASE WHEN T.NeedInvoice = 0 THEN 'Billable'
WHEN T.NeedInvoice = 1 THEN 'Non-Billable'
WHEN T.NeedInvoice = 2 THEN 'In Progress'
WHEN T.NeedInvoice = 3 THEN 'Overtime'
WHEN T.NeedInvoice = 4 THEN 'Non-Billable, No Cost'
WHEN T.NeedInvoice IS NULL THEN 'Not Defined'
ELSE L.Value END as [name],
CONVERT(decimal(18,2),SUM(T.HoursDone)) as [y]
From Timesheet T
Left Join Lookup L
ON T.NeedInvoice = L.LookupID
Left Join DevAppointment DA
ON T.DevApptID = DA.DevApptID
Left Join Users U
ON T.DeveloperID = U.UserID
Left Join Staff S
ON U.StaffID = S.StaffID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Where CharIndex(',' + convert(varchar,T.DeveloperID) +',' ,  ',' + @UserID + ',') > 0
AND CAST(T.TimesheetDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,S.Departmentid) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
Group by T.NeedInvoice,L.Value
END
ELSE IF (@WidgetName = 'TimesheetPeriod')
BEGIN
Select
DATENAME(dw,T.TimesheetDate) as [name],
CONVERT(Decimal(18,2),SUM(T.HoursDone)) as [y]
From Timesheet T
Left Join Users U
ON T.DeveloperID = U.UserID
Left Join Staff S
ON U.StaffID = S.StaffID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
Where CharIndex(',' + convert(varchar,T.DeveloperID) +',' ,  ',' + @UserID + ',') > 0
AND CAST(T.TimesheetDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,S.Departmentid) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
Group By DATENAME(dw,T.TimesheetDate)
Order By CASE WHEN DATENAME(dw,T.TimesheetDate) = 'Monday' THEN 1
WHEN DATENAME(dw,T.TimesheetDate) = 'Tuesday' THEN 2
WHEN DATENAME(dw,T.TimesheetDate) = 'Wednesday' THEN 3
WHEN DATENAME(dw,T.TimesheetDate) = 'Thursday' THEN 4
WHEN DATENAME(dw,T.TimesheetDate) = 'Friday' THEN 5
WHEN DATENAME(dw,T.TimesheetDate) = 'Saturday' THEN 6
WHEN DATENAME(dw,T.TimesheetDate) = 'Sunday' THEN 7 END
END
ELSE IF (@WidgetName = 'AverageHoursWorked')
BEGIN
SELECT
ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,'') AS SalesCon,
S.StaffPicture,
Cast(C.[AvgHours] as float) as AVGHours
FROM (Select
C.UserID,
[TotalHours] / [Count] as [AvgHours]
FROM
(Select
COUNT(*) as [Count],
SUM(CL.[Hours]) as [TotalHours],
CL.UserID
From(
Select
SUM(DATEDIFF(HOUR,ClockIN,ClockOUT)) as [Hours],
CAST(ClockIn as date) as [Date],
UserID as [UserID]
From User_clockIn
Where CAST(ClockIn AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
Group By CAST(ClockIn as date),UserID) CL
Group By UserID) C) C
LEFT JOIN Users U
ON U.UserID = C.UserID
LEFT JOIN Staff S
ON S.StaffID = U.StaffID
WHERE ISNULL(S.isActive,0) = 1
order by S.Firstname, ISNULL(S.Surname,'')
END
ELSE IF (@WidgetName = 'SalesConsClockedIn')
BEGIN
Select
CASE WHEN (select TOP 1 ID from User_clockIn where CAST(CreatedDate as date) = CAST(GetDATE() as date) AND U.UserID = UserID AND ClockOut IS NULL order by CreatedDate desc) IS NOT NULL THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END as [IsClockedIn],
S.Firstname + ' ' + S.Surname as [SalesCon],
S.StaffPicture
From Staff S
Left Join Users U
ON S.StaffID = U.StaffID
Where ISNULL(S.IsActive,0) = 1
order by S.Firstname, ISNULL(S.Surname,'')
END

ELSE IF (@WidgetName = 'TicketsClosedByConsultant')
BEGIN
Select
U.FirstName + ' ' + U.Surname as [name],
CONVERT(Decimal(18,2),COUNT(*)) as [y]
From Tickets T
--Left Join (Select * From ticketStatus_log Where CurrentStatus LIKE '%Complete%') TS
--ON T.TicketID = TS.TicketID
Left Join Users U
ON T.userID = U.UserID
Left Join Lookup L
ON T.tStatus = L.LookupID
Left Join UserReportCategories UR
ON U.USerID = UR.UserID
Where (L.VAlue LIKE '%Complete%')
AND CAST(T.DateCompleted AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,T.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
AND CharIndex(',' + convert(varchar,T.userID) +',' ,  ',' + @UserID + ',') > 0
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
Group By U.FirstName,U.Surname
END

ELSE IF (@WidgetName = 'ActiveTicketsByStatus')
BEGIN
Select
L.Value as [name],
CONVERT(Decimal(18,2),COUNT(*)) as [y]
From Tickets T
Left Join Lookup L
ON T.tStatus = L.LookupID
Where L.Value NOT LIKE '%Complete%' AND L.Value NOT LIKE '%Cancel%'
AND CAST(T.DateCaptured AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,T.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
AND CharIndex(',' + convert(varchar,T.userID) +',' ,  ',' + @UserID + ',') > 0
Group By L.Value
END

ELSE IF (@WidgetName = 'ActiveTicketsByUser')
BEGIN
Select
U.FirstName + ' ' + U.Surname as [name],
CONVERT(Decimal(18,2),COUNT(*)) as [y]
From Tickets T
Left Join Users U
ON T.userID = U.UserID
Left Join Lookup L
ON T.tStatus = L.LookupID
Where L.Value NOT LIKE '%Complete%' AND L.Value NOT LIKE '%Cancel%'
AND CAST(T.DateCaptured AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,T.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
AND CharIndex(',' + convert(varchar,T.userID) +',' ,  ',' + @UserID + ',') > 0
Group By U.FirstName,U.Surname
END

ELSE IF (@WidgetName = 'TopTicketsByCompany')
BEGIN
Select Top 10
E.Company as [name],
CONVERT(Decimal(18,2),COUNT(*)) as [y]
From Tickets T
Left Join Entity E
ON T.EntityID = E.EntityID
Left Join Lookup L
ON T.tStatus = L.LookupID
Where /*ISNULL(T.isComplete,0) = 0 AND L.Value NOT LIKE '%Complete%' AND L.Value NOT LIKE '%Cancel%'
AND*/ CAST(T.DateCaptured AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,T.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
AND CharIndex(',' + convert(varchar,T.userID) +',' ,  ',' + @UserID + ',') > 0
Group By E.Company
Order By COUNT(*) DESC
END

ELSE IF (@WidgetName = 'TotalTicketsByType')
BEGIN
Select
L.Value as [name],
CONVERT(Decimal(18,2),COUNT(*)) as [y]
From Tickets T
Left Join Lookup L
ON T.TicketType = L.LookupID
Left Join Lookup LS
ON T.tStatus = LS.LookupID
Where LS.Value NOT LIKE '%Complete%' AND LS.Value NOT LIKE '%Cancel%'
AND CAST(T.DateCaptured AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,T.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
AND CharIndex(',' + convert(varchar,T.userID) +',' ,  ',' + @UserID + ',') > 0
Group By L.Value
END

ELSE IF (@WidgetName = 'TicketsCompletedByDay')
BEGIN
Select
DATENAME(dw,T.DateCompleted) as [name],
CONVERT(Decimal(18,2),COUNT(*)) as [y]
From Tickets T
Left Join Users U
ON T.userID = U.UserID
Left Join Lookup L
ON T.tStatus = L.LookupID
Where (L.Value LIKE '%Complete%' OR L.Value LIKE '%Cancel%')
AND CharIndex(',' + convert(varchar,T.userID) +',' ,  ',' + @UserID + ',') > 0
AND CAST(T.DateCompleted AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,T.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
AND CharIndex(',' + convert(varchar,T.userID) +',' ,  ',' + @UserID + ',') > 0
Group By DATENAME(dw,T.DateCompleted)
Order By CASE WHEN DATENAME(dw,T.DateCompleted) = 'Monday' THEN 1
WHEN DATENAME(dw,T.DateCompleted) = 'Tuesday' THEN 2
WHEN DATENAME(dw,T.DateCompleted) = 'Wednesday' THEN 3
WHEN DATENAME(dw,T.DateCompleted) = 'Thursday' THEN 4
WHEN DATENAME(dw,T.DateCompleted) = 'Friday' THEN 5
WHEN DATENAME(dw,T.DateCompleted) = 'Saturday' THEN 6
WHEN DATENAME(dw,T.DateCompleted) = 'Sunday' THEN 7 END
END
ELSE IF (@WidgetName = 'TicketsNewPerDay')
BEGIN
Select
DATENAME(dw,T.DateCaptured) as [name],
CONVERT(Decimal(18,2),COUNT(*)) as [y]
From Tickets T
Left Join Users U
ON T.userID = U.UserID
Left Join Lookup L
ON T.tStatus = L.LookupID
Where  CAST(T.DateCaptured AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,T.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
Group By DATENAME(dw,T.DateCaptured)
Order By CASE WHEN DATENAME(dw,T.DateCaptured) = 'Monday' THEN 1
WHEN DATENAME(dw,T.DateCaptured) = 'Tuesday' THEN 2
WHEN DATENAME(dw,T.DateCaptured) = 'Wednesday' THEN 3
WHEN DATENAME(dw,T.DateCaptured) = 'Thursday' THEN 4
WHEN DATENAME(dw,T.DateCaptured) = 'Friday' THEN 5
WHEN DATENAME(dw,T.DateCaptured) = 'Saturday' THEN 6
WHEN DATENAME(dw,T.DateCaptured) = 'Sunday' THEN 7 END
END
ELSE IF (@WidgetName = 'TicketExpiryDetails')
BEGIN
DECLARE @CurrentTime datetime = GetDate()

Select
T.TicketID AS [TicketNo],
E.Company as [Company],
L.Value AS [TicketType],
ST.Value as [CurrentStatus],
U.FirstName + ' ' + U.Surname as [AssignedUser],
TSL.Date as [LastStatuschange],
LS.Info + 'Hrs' as [ExpiryHourRules],
DATEDIFF(HOUR,T.DAteCaptured,@CurrentTime) AS [HoursExpired],
LS.Value as [Priority],
ISNULL(L.Colour,'#000000') as TicketTypeColor,
ISNULL(LS.Colour,'#000000') as PriorityColor,
T.DateCaptured
From Tickets T
Left Join Entity E
ON T.EntityID = E.EntityID
Left Join Users U
ON T.userID = U.UserID
Left Join Lookup L
ON T.TicketType = L.LookupID
Left Join (Select * From Lookup Where Class = 'TicketPriority') LS
ON T.PriorityID = LS.LookupID
Left Join (SElect MAX(TicketID) as [TicketID], MAX(Date) as [Date], Max(CurrentStatus) as [CurrentStatus] From ticketStatus_log Group By TicketID) TSL
ON T.ticketID = TSL.TicketID --AND TSL.CurrentStatus = LS.Value
Left Join Lookup ST
ON T.tStatus = ST.LookupID
Where ST.Value NOT LIKE '%Complete%' AND ST.Value NOT LIKE '%Cancel%'
AND DATEDIFF(HOUR,T.DAteCaptured,@CurrentTime) > Convert(int,LS.Info)
--AND LS.TimeToExpiry IS NOT NULL
--AND TSL.Date IS NOT NULL
AND CAST(T.DateCaptured AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,T.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
AND CharIndex(',' + convert(varchar,T.userID) +',' ,  ',' + @UserID + ',') > 0
END

ELSE IF (@WidgetName = 'QuotesPipeline')
BEGIN
Select
UPPER(Q.DocStatus) as [Status],
COUNT(Q.DocID) as [Count],
SUM(Q.TotalExcl) as [Total]
From V_QUOTE_LIST Q
Left Join Users U
ON Q.CreatedBy = U.UserID
Left Join Staff s
ON U.StaffID = S.StaffID
Left Join UserReportCategories UR
ON U.USerID = UR.UserID
Where CharIndex(',' + convert(varchar,Q.CreatedBy) +',' ,  ',' + @UserID + ',') > 0
AND CAST(Q.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,Q.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
Group By Q.DocStatus
Order By SUM(Q.TotalExcl)
END
ELSE IF (@WidgetName = 'ProjectsByActualTime')

BEGIN
Select Top 10
P.ProjectName as [name],
Convert(decimal(18,2),SUM(T.HoursDone)) as [y]
From Projects P
Left Join Timesheet T
ON P.ProjectID = T.ProjectID
Left Join Lookup L
ON T.NeedInvoice = L.LookupID
Left Join Users U
ON T.DeveloperID = U.UserID
Left Join Staff S
ON U.StaffID = S.StaffID
Left Join ProjectState PS
ON P.ProjectStateID = PS.ProjectStateID
Left Join UserReportCategories UR
ON U.USerID = UR.UserID
WHERE ISNULL(P.isJob,0) = 0 AND CAST(T.TimesheetDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND CharIndex(',' + convert(varchar,U.userID) +',' ,  ',' + @UserID + ',') > 0
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND ISNULL(PS.ProjectState,'') NOT LIKE '%InActive%'
Group By P.ProjectName
Order By SUM(T.HoursDone) DESC
END

ELSE IF (@WidgetName = 'ProjectsByStatus')

BEGIN
Select
ISNULL(PS.ProjectState,'Not Defined') AS [name],
Convert(decimal(18,2),COUNT(*)) as [y]
From Projects P
Left Join ProjectState PS
ON P.ProjectStateID = PS.ProjectStateID
where ISNULL(P.isJob,0) = 0
GROUP By PS.ProjectState
END

ELSE IF(@WidgetName = 'LeadSalesConsultant')
BEGIN
select U.Firstname + ' ' + U.Surname as [name], CONVERT(decimal(18,2),COUNT(*)) as [y] from LeadDetails ld
JOIN Users u on ld.SalesConsID = u.StaffID
join Staff s on u.StaffID = s.StaffID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
where ISNULL(ld.isDeal,0) = 0
AND CAST(ld.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND CharIndex(',' + convert(varchar,U.userID) +',' ,  ',' + @UserID + ',') > 0
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,ld.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
group by U.FirstName,U.Surname
END

ELSE IF(@WidgetName = 'DealSalesConsultant')
BEGIN
select U.Firstname + ' ' + U.Surname as [name], CONVERT(decimal(18,2),COUNT(*)) as [y] from LeadDetails ld
JOIN Users u on ld.SalesConsID = u.StaffID
join Staff s on u.StaffID = s.StaffID
Left Join UserReportCategories UR ON U.USerID = UR.UserID
where ld.isDeal = 1
AND CAST(ld.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND CharIndex(',' + convert(varchar,U.userID) +',' ,  ',' + @UserID + ',') > 0
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,ld.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
group by U.FirstName,U.Surname
END

ELSE IF (@WidgetName = 'LeadBySource')
BEGIN
select L.Value as [name], CONVERT(decimal(18,2),COUNT(*)) as [y],CONVERT(decimal(18,2),SUM(ISNULL(ld.InitialAmount,0))) as [Value] from LeadDetails ld
JOIN (SElect * From Lookup where Class = 'LeadFrom') L
ON LD.LeadFromID = L.LookupID
JOIN Users u on ld.SalesConsID = u.StaffID
join Staff s on u.StaffID = s.StaffID
Left Join UserReportCategories UR
ON U.UserID = UR.UserID
where ISNULL(ld.isDeal,0) = 0
AND CAST(ld.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND CharIndex(',' + convert(varchar,U.userID) +',' ,  ',' + @UserID + ',') > 0
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,ld.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
group by L.Value
END

ELSE IF (@WidgetName = 'DealBySource')
BEGIN
select L.Value as [name], CONVERT(decimal(18,2),COUNT(*)) as [y],CONVERT(decimal(18,2),SUM(ISNULL(ld.InitialAmount,0))) as [Value] from LeadDetails ld
JOIN (SElect * From Lookup where Class = 'LeadFrom') L
ON LD.LeadFromID = L.LookupID
JOIN Users u on ld.SalesConsID = u.StaffID
join Staff s on u.StaffID = s.StaffID
Left Join UserReportCategories UR on U.USerID = UR.UserID
where ld.isDeal = 1
AND CAST(ld.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND CharIndex(',' + convert(varchar,U.userID) +',' ,  ',' + @UserID + ',') > 0
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,ld.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
group by L.Value
END

ELSE IF (@WidgetName = 'LeadByProbability')
BEGIN
select L.Value as [name], CONVERT(decimal(18,2),COUNT(*)) as [y] from LeadDetails ld
JOIN (SElect * From Lookup where Class = 'pipelineprobability') L
ON LD.ProbabilityID = L.LookupID
JOIN Users u on ld.SalesConsID = u.StaffID
join Staff s on u.StaffID = s.StaffID
Left Join UserReportCategories UR on U.UserID = UR.UserID
where ISNULL(ld.isDeal,0) = 0
AND CAST(ld.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND CharIndex(',' + convert(varchar,U.userID) +',' ,  ',' + @UserID + ',') > 0
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,ld.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
group by L.Value
END

ELSE IF (@WidgetName = 'DealByProbability')
BEGIN
select L.Value as [name], CONVERT(decimal(18,2),COUNT(*)) as [y] from LeadDetails ld
JOIN (SElect * From Lookup where Class = 'pipelineprobability') L
ON LD.ProbabilityID = L.LookupID
JOIN Users u on ld.SalesConsID = u.StaffID
join Staff s on u.StaffID = s.StaffID
Left Join UserReportCategories UR on U.UserID = UR.UserID
where ld.isDeal = 1
AND CAST(ld.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND CharIndex(',' + convert(varchar,U.userID) +',' ,  ',' + @UserID + ',') > 0
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,ld.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
group by L.Value
END

ELSE IF (@WidgetName = 'LeadReasonForLoss')
BEGIN
select L.Value as [name], CONVERT(decimal(18,2),COUNT(*)) as [y] from LeadDetails ld
JOIN (SElect * From Lookup where Class = 'LeadDisqualifiedReason') L
ON LD.RejectReasonID = L.LookupID
JOIN Users u on ld.SalesConsID = u.StaffID
join Staff s on u.StaffID = s.StaffID
Left Join UserReportCategories UR on U.UserID = UR.UserID
where ISNULL(ld.isDeal,0) = 0
AND CAST(ld.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND CharIndex(',' + convert(varchar,U.userID) +',' ,  ',' + @UserID + ',') > 0
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,ld.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
group by L.Value
END

ELSE IF (@WidgetName = 'DealReasonForLoss')
BEGIN
select L.Value as [name], CONVERT(decimal(18,2),COUNT(*)) as [y] from LeadDetails ld
JOIN (SElect * From Lookup where Class = 'DealLostReason') L
ON LD.RejectReasonID = L.LookupID
JOIN Users u on ld.SalesConsID = u.StaffID
join Staff s on u.StaffID = s.StaffID
Left Join UserReportCategories UR on U.UserID = UR.UserID
where ld.isDeal = 1
AND CAST(ld.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND CharIndex(',' + convert(varchar,U.userID) +',' ,  ',' + @UserID + ',') > 0
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,ld.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
group by L.Value
END

ELSE IF (@WidgetName = 'LeadBySalesRegion')
BEGIN
select L.Value as [name], CONVERT(decimal(18,2),COUNT(*)) as [y] from LeadDetails ld
JOIN (SElect * From Lookup where Class = 'salesregions') L
ON LD.Sales_Region = L.LookupID
JOIN Users u on ld.SalesConsID = u.StaffID
join Staff s on u.StaffID = s.StaffID
Left Join UserReportCategories UR on U.UserID = UR.UserID
where ISNULL(ld.isDeal,0) = 0
AND CAST(ld.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND CharIndex(',' + convert(varchar,U.userID) +',' ,  ',' + @UserID + ',') > 0
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,ld.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
group by L.Value
END

ELSE IF (@WidgetName = 'DealBySalesRegion')
BEGIN
select L.Value as [name], CONVERT(decimal(18,2),COUNT(*)) as [y] from LeadDetails ld
JOIN (SElect * From Lookup where Class = 'salesregions') L
ON LD.Sales_Region = L.LookupID
JOIN Users u on ld.SalesConsID = u.StaffID
join Staff s on u.StaffID = s.StaffID
Left Join UserReportCategories UR on U.UserID = UR.UserID
where ld.isDeal = 1
AND CAST(ld.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND CharIndex(',' + convert(varchar,U.userID) +',' ,  ',' + @UserID + ',') > 0
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,ld.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
group by L.Value
END

ELSE IF (@WidgetName = 'LeadsPerMonth')
BEGIN
select DATENAME(MONTH,ld.DateCreated) +' - '+ Convert(varchar(50),YEAR(ld.DateCreated)) as [name], CONVERT(decimal(18,2),COUNT(*)) as [y] from LeadDetails ld
JOIN Users u on ld.SalesConsID = u.StaffID
join Staff s on u.StaffID = s.StaffID
Left Join UserReportCategories UR on U.UserID = UR.UserID
where ISNULL(ld.isDeal,0) = 0
AND CAST(ld.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND CharIndex(',' + convert(varchar,U.userID) +',' ,  ',' + @UserID + ',') > 0
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,ld.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
group by YEAR(ld.DateCreated),DATENAME(MONTH,ld.DateCreated),MONTH(ld.DateCreated)
Order By MONTH(ld.DateCreated)
END

ELSE IF (@WidgetName = 'LeadsConversionRatio')
BEGIN
WITH CTE AS (
select
U.Firstname + ' ' + U.Surname as [name],
CONVERT(decimal(18,2),COUNT(*)) as [y],
CONVERT(decimal(18,2),Count(L.LeadID)) as [Y2]
from LeadDetails ld
JOIN Users u on ld.SalesConsID = u.StaffID
join Staff s on u.StaffID = s.StaffID
Left Join UserReportCategories UR on U.UserID = UR.UserID
Left Join (SElect * From LeadDetails LD JOIN Lookup L ON LD.StatusID = L.LookupID Where L.Value LIKE '%Won%') L
ON LD.LeadID = L.LeadID
where ld.isDeal = 1
AND CAST(LD.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND CharIndex(',' + convert(varchar,U.userID) +',' ,  ',' + @UserID + ',') > 0
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,ld.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
group by U.FirstName,U.Surname)
Select
Name,
CAST(ROUND((Y2/Y)*100,2) as Decimal(18,2)) as [y]
From CTE
END

ELSE IF (@WidgetName = 'PlannedAppointmentsVSActual')
BEGIN
Select
CONVERT(decimal(18,2),Count(A.AppointmentID)) as [PlannedAppointments],
CONVERT(decimal(18,2),CASE WHEN COUNT(AA.AppointmentID) > 0 THEN COUNT(AA.AppointmentID) ELSE 0 END) AS [HeldAppointments]
From Appointment A
Left Join (SElect * From Appointment Where Held = 1) AA
ON A.AppointmentID = AA.AppointmentID
Where CharIndex(',' + convert(varchar,A.ForUserID) +',' ,  ',' + @UserID + ',') > 0
AND A.ActualStartDate BETWEEN DATEADD(Day,-7,GETDATE()) AND GETDATE()
END

ELSE IF (@WidgetName = 'PlannedCallsVSActual')
BEGIN
Select
CONVERT(decimal(18,2),COUNT(C.CallLogID)) as [PlannedCalls],
CONVERT(decimal(18,2),COUNT(CC.CallLogID)) as [MadeCalls]
From CallLog C
Left Join (Select * From CallLog Where isComplete = 1) CC
ON C.CallLogID = CC.CallLogID
Where CharIndex(',' + convert(varchar,C.UserID) +',' ,  ',' + @UserID + ',') > 0
AND C.[Date] BETWEEN DATEADD(Day,-7,GETDATE()) AND GETDATE()
END

ELSE IF (@WidgetName = 'ActualActivitiesVSKPI')
BEGIN
Select
CAST(ISNULL(SUM(UT.Quantity),0) as float) AS [LastWeekAppointmentTarget],
CAST(ISNULL(SUM(LASTA.[Count]),0) as float) as [LastWeekActualAppointments],
CAST(ISNULL(SUM(UC.Quantity),0) as float) as [LastWeekCallTarget],
CAST(ISNULL(SUM(LASTC.[Count]),0) as float) as [LastWeekActualCalls],
CAST(ISNULL(SUM(UT.Quantity),0) as float) as [AppointmentTargetThisWeek],
CAST(ISNULL(SUM(THISA.[Count]),0) as float) as [ActualAppointmentsThisWeek],
CAST(ISNULL(SUM(UC.Quantity),0) as float) as [CallsTargetThisWeek],
CAST(ISNULL(SUM(THISC.[Count]),0) as float) AS [ActualCallsThisWeek]
From (Select * From UserTargets Where Activity = 'Appointments') UT
LEFT JOIN (Select COUNT(AppointmentID) as [Count],ForUserID From Appointment Where CAST(ActualStartDate as date)
BETWEEN CAST(DATEADD(dd,  0, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0)) AS DATE)
AND CAST(DATEADD(dd,  6, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0)) as DATE) Group By ForUserID) LASTA
ON UT.UserID = LASTA.ForUserID AND UT.Activity = 'Appointments'
Left Join (Select * From UserTargets Where Activity = 'Calls') UC
ON UT.UserID = UC.UserID
Left Join (Select COUNT(CallLogID) as [Count], USerID From CallLog Where CAST([Date] as date)
BETWEEN CAST(DATEADD(dd,  0, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0)) AS DATE)
AND CAST(DATEADD(dd,  6, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0)) as DATE) Group By UserID) LASTC
ON UC.UserID = LASTC.UserID AND UC.Activity = 'Calls'
LEFT JOIN (Select COUNT(AppointmentID) as [Count],ForUserID From Appointment Where CAST(ActualStartDate as date)
BETWEEN CAST(DATEADD(dd,  0, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())), 0)) AS DATE)
AND CAST(DATEADD(dd,  6, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())), 0)) as DATE) Group By ForUserID) THISA
ON UT.UserID = THISA.ForUserID AND UT.Activity = 'Appointments'
Left Join (Select COUNT(CallLogID) as [Count], USerID From CallLog Where CAST([Date] as date)
BETWEEN CAST(DATEADD(dd,  0, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())), 0)) AS DATE)
AND CAST(DATEADD(dd,  6, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())), 0)) as DATE) Group By UserID) THISC
ON UC.UserID = THISC.UserID AND UC.Activity = 'Calls'
Where UT.PeriodType = 'Weekly' AND UC.PeriodType = 'Weekly'
AND ((CharIndex(',' + convert(varchar,UT.UserID) +',' ,  ',' + @UserID + ',') > 0) OR (CharIndex(',' + convert(varchar,UC.UserID) +',' ,  ',' + @UserID + ',') > 0))
END

ELSE IF (@WidgetName = 'ActualActivitiesVSKPIDivision')
BEGIN

Select
L.Value as [Division],
CAST(ISNULL(SUM(UT.Quantity),0) as float) AS [LastWeekAppointmentTarget],
CAST(ISNULL(SUM(LASTA.[Count]),0) as float) as [LastWeekActualAppointments],
CAST(ISNULL(SUM(UC.Quantity),0) as float) as [LastWeekCallTarget],
CAST(ISNULL(SUM(LASTC.[Count]),0) as float) as [LastWeekActualCalls],
CAST(ISNULL(SUM(UT.Quantity),0) as float) as [AppointmentTargetThisWeek],
CAST(ISNULL(SUM(THISA.[Count]),0) as float) as [ActualAppointmentsThisWeek],
CAST(ISNULL(SUM(UC.Quantity),0) as float) as [CallsTargetThisWeek],
CAST(ISNULL(SUM(THISC.[Count]),0) as float) AS [ActualCallsThisWeek]
From (Select * From UserTargets Where Activity = 'Appointments') UT
LEFT JOIN (Select COUNT(AppointmentID) as [Count],ForUserID From Appointment Where CAST(ActualStartDate as date)
BETWEEN CAST(DATEADD(dd,  0, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0)) AS DATE)
AND CAST(DATEADD(dd,  6, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0)) as DATE) Group By ForUserID) LASTA
ON UT.UserID = LASTA.ForUserID AND UT.Activity = 'Appointments'
Left Join (Select * From UserTargets Where Activity = 'Calls') UC
ON UT.UserID = UC.UserID
Left Join (Select COUNT(CallLogID) as [Count], USerID From CallLog Where CAST([Date] as date)
BETWEEN CAST(DATEADD(dd,  0, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0)) AS DATE)
AND CAST(DATEADD(dd,  6, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0)) as DATE) Group By UserID) LASTC
ON UC.UserID = LASTC.UserID AND UC.Activity = 'Calls'
LEFT JOIN (Select COUNT(AppointmentID) as [Count],ForUserID From Appointment Where CAST(ActualStartDate as date)
BETWEEN CAST(DATEADD(dd,  0, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())), 0)) AS DATE)
AND CAST(DATEADD(dd,  6, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())), 0)) as DATE) Group By ForUserID) THISA
ON UT.UserID = THISA.ForUserID AND UT.Activity = 'Appointments'
Left Join (Select COUNT(CallLogID) as [Count], USerID From CallLog Where CAST([Date] as date)
BETWEEN CAST(DATEADD(dd,  0, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())), 0)) AS DATE)
AND CAST(DATEADD(dd,  6, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())), 0)) as DATE) Group By UserID) THISC
ON UC.UserID = THISC.UserID AND UC.Activity = 'Calls'
Left Join Users U
ON UT.USerID = U.USerId AND UC.USerID = U.UserID
Left Join Lookup L
ON U.DefaultdivisionID = L.LookupID
Where /*UT.PeriodType = 'Weekly' AND UC.PeriodType = 'Weekly'
AND */((CharIndex(',' + convert(varchar,UT.UserID) +',' ,  ',' + @UserID + ',') > 0) OR (CharIndex(',' + convert(varchar,UC.UserID) +',' ,  ',' + @UserID + ',') > 0))
Group By L.Value
END

ELSE IF (@WidgetName = 'ActualActivitiesVSKPIReportCat')
BEGIN
Select
L.Value as [ReportCategory],
CAST(ISNULL(SUM(UT.Quantity),0) as float) AS [LastWeekAppointmentTarget],
CAST(ISNULL(SUM(LASTA.[Count]),0) as float) as [LastWeekActualAppointments],
CAST(ISNULL(SUM(UC.Quantity),0) as float) as [LastWeekCallTarget],
CAST(ISNULL(SUM(LASTC.[Count]),0) as float) as [LastWeekActualCalls],
CAST(ISNULL(SUM(UT.Quantity),0) as float) as [AppointmentTargetThisWeek],
CAST(ISNULL(SUM(THISA.[Count]),0) as float) as [ActualAppointmentsThisWeek],
CAST(ISNULL(SUM(UC.Quantity),0) as float) as [CallsTargetThisWeek],
CAST(ISNULL(SUM(THISC.[Count]),0) as float) AS [ActualCallsThisWeek]
From (Select * From UserTargets Where Activity = 'Appointments') UT
LEFT JOIN (Select COUNT(AppointmentID) as [Count],ForUserID From Appointment Where CAST(ActualStartDate as date)
BETWEEN CAST(DATEADD(dd,  0, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0)) AS DATE)
AND CAST(DATEADD(dd,  6, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0)) as DATE) Group By ForUserID) LASTA
ON UT.UserID = LASTA.ForUserID AND UT.Activity = 'Appointments'
Left Join (Select * From UserTargets Where Activity = 'Calls') UC
ON UT.UserID = UC.UserID
Left Join (Select COUNT(CallLogID) as [Count], USerID From CallLog Where CAST([Date] as date)
BETWEEN CAST(DATEADD(dd,  0, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0)) AS DATE)
AND CAST(DATEADD(dd,  6, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0)) as DATE) Group By UserID) LASTC
ON UC.UserID = LASTC.UserID AND UC.Activity = 'Calls'
LEFT JOIN (Select COUNT(AppointmentID) as [Count],ForUserID From Appointment Where CAST(ActualStartDate as date)
BETWEEN CAST(DATEADD(dd,  0, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())), 0)) AS DATE)
AND CAST(DATEADD(dd,  6, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())), 0)) as DATE) Group By ForUserID) THISA
ON UT.UserID = THISA.ForUserID AND UT.Activity = 'Appointments'
Left Join (Select COUNT(CallLogID) as [Count], USerID From CallLog Where CAST([Date] as date)
BETWEEN CAST(DATEADD(dd,  0, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())), 0)) AS DATE)
AND CAST(DATEADD(dd,  6, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())), 0)) as DATE) Group By UserID) THISC
ON UC.UserID = THISC.UserID AND UC.Activity = 'Calls'
Left Join Users U
ON UT.USerID = U.USerId AND UC.USerID = U.UserID
LEFT JOIN (SElect MIN(UserID) as UserID, ReportCategoryID From UserReportCategories Group By ReportCategoryID) UR
ON U.USerID = UR.UserID
Left Join Lookup L
ON UR.ReportCategoryID = L.LookupID
Where /*UT.PeriodType = 'Weekly' AND UC.PeriodType = 'Weekly'
AND*/ ((CharIndex(',' + convert(varchar,UT.UserID) +',' ,  ',' + @UserID + ',') > 0) OR (CharIndex(',' + convert(varchar,UC.UserID) +',' ,  ',' + @UserID + ',') > 0))
Group By L.Value
END
ELSE IF(@WidgetName = 'OnboardStatusChart')
BEGIN
select st.Value as [name], CONVERT(decimal(18,2),COUNT(*)) as [y] from StaffDetails s
left join Onboarding ob
on s.StaffDetailsID=ob.StaffDetailID
left join (select LookupID,Value from Lookup where Class='OnboardStaffStatus') st
on s.OnboardStaffStatusID=st.LookupID
where CharIndex(',' + convert(varchar,ob.InterviewerID) +',' ,  ',' + @UserID + ',') > 0
AND CAST(ob.OnboardNextDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
group by s.OnboardStaffStatusID,st.Value
END
ELSE IF(@WidgetName = 'InterviewStatusChart')
BEGIN
select st.Value as [name], CONVERT(decimal(18,2),COUNT(*)) as [y] from StaffDetails s
left join Onboarding ob
on s.StaffDetailsID=ob.StaffDetailID
left join (select LookupID,Value from Lookup where Class='OnboardStatus') st
on ob.StatusID=st.LookupID
where ob.InterviewBoardID = @InterviewboardID
AND CharIndex(',' + convert(varchar,ob.InterviewerID) +',' ,  ',' + @UserID + ',') > 0
AND CAST(OnboardNextDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
group by ob.StatusID,st.Value
END
ELSE IF(@WidgetName = 'TimesheetHoursStaffChart')
BEGIN
SELECT 
CASE WHEN isnull(S.Nickname,'') = '' THEN S.Firstname ELSE S.NickName END + ' ' + isnull(S.surname,'') as [name],
CONVERT(Decimal(18,2),SUM(T.HoursDone)) AS [y]
FROM Timesheet T
LEFT JOIN Users U ON T.DeveloperID = U.UserID
LEFT JOIN Staff S ON U.StaffID = S.StaffID
LEFT JOIN Projects P ON P.ProjectID = T.ProjectID
WHERE
CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
AND CAST(T.TimesheetDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,p.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,U.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
Group By S.Nickname,S.Firstname,S.surname
ORDER By [name]
END
ELSE IF(@WidgetName = 'TimesheetHoursModulesChart')
BEGIN
SELECT 
M.ModuleName as [name],
CONVERT(Decimal(18,2),SUM(T.HoursDone)) AS [y]
FROM Timesheet T
LEFT JOIN Users U ON T.DeveloperID = U.UserID
LEFT JOIN Staff S ON U.StaffID = S.StaffID
LEFT JOIN Modules M ON T.ModuleID = M.ModuleID
LEFT JOIN Projects P ON P.ProjectID = T.ProjectID
WHERE
CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
AND CAST(T.TimesheetDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,p.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,U.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
Group By M.ModuleName
ORDER By M.ModuleName
END
ELSE IF (@WidgetName = 'DealsVsTargetSummary')
BEGIN

DECLARE @DealsTargetActual as TABLE
(
	StaffID int,
	UserID int,
	StaffName varchar(1000),
	StaffImage varchar(max),
	LastMonthTarget float,
	LastMonthActual float,
	LastMonthDiff float,
	LastFourTarget float,
	LastFourActual float,
	LastFourDiff float,
	LastsixTarget float,
	LastsixActual float,
	LastsixDiff float,
	LastTwelveTarget float,
	LastTwelveActual float,
	LastTwelveDiff float
)
Insert Into @DealsTargetActual (StaffID, USerID, StaffName, StaffImage, LastMonthActual)
Select
	S.StaffId,
	U.UserID,
	ISNULL(S.FirstName,'') + ISNULL(' ' + S.Surname,'') as [Name],
	S.StaffPicture,
	SUM(LD.InitialAmount)
From LeadDetails LD
Left Join Staff S 
ON LD.SalesConsID = S.StaffID
Left Join Users U
ON S.StaffID = U.StaffID
Left Join (Select MAX(StatusID) as StatusID, MAX([Date]) as [Date], LeadID From LeadStatusLog Where StatusID = @WonStatus AND [Date] > DATEADD(month,-1,@StartDate) Group By LeadID) LSL
ON LD.LeadID = LSL.LeadID
Where 
(@DivisionID is null OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0) AND
LSL.LeadID IS NOT NULL
Group By S.StaffID,U.UserID,S.Firstname,S.Surname,S.StaffPicture



Update DTA
Set LastFourActual = LD.[InitialAmount] 
From @DealsTargetActual DTA
Left Join (Select SUM(LD.InitialAmount) as [InitialAmount], LD.SalesConsID From LeadDetails LD
				Left Join Staff S 
				ON LD.SalesConsID = S.StaffID
				Left Join Users U
				ON S.StaffID = U.StaffID
				Left Join (Select MAX(StatusID) as StatusID, MAX([Date]) as [Date], LeadID From LeadStatusLog Where StatusID = @WonStatus AND [Date] > DATEADD(month,-4,@StartDate) Group By LeadID) LSL
				ON LD.LeadID = LSL.LeadID
				Where (@DivisionID is null OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0) AND
				LSL.LeadID IS NOT NULL
				Group By LD.SalesConsID) LD
ON DTA.StaffID = LD.SalesConsID

Update DTA
Set LastsixActual = LD.[InitialAmount] 
From @DealsTargetActual DTA
Left Join (Select SUM(LD.InitialAmount) as [InitialAmount], LD.SalesConsID From LeadDetails LD
				Left Join Staff S 
				ON LD.SalesConsID = S.StaffID
				Left Join Users U
				ON S.StaffID = U.StaffID
				Left Join (Select MAX(StatusID) as StatusID, MAX([Date]) as [Date], LeadID From LeadStatusLog Where StatusID = @WonStatus AND [Date] > DATEADD(month,-6,@StartDate) Group By LeadID) LSL
				ON LD.LeadID = LSL.LeadID
				Where (@DivisionID is null OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0) AND
				LSL.LeadID IS NOT NULL
				Group By LD.SalesConsID) LD
ON DTA.StaffID = LD.SalesConsID

Update DTA
Set LastTwelveActual = LD.[InitialAmount] 
From @DealsTargetActual DTA
Left Join (Select SUM(LD.InitialAmount) as [InitialAmount], LD.SalesConsID From LeadDetails LD
				Left Join Staff S 
				ON LD.SalesConsID = S.StaffID
				Left Join Users U
				ON S.StaffID = U.StaffID
				Left Join (Select MAX(StatusID) as StatusID, MAX([Date]) as [Date], LeadID From LeadStatusLog Where StatusID = @WonStatus AND [Date] > DATEADD(month,-12,@StartDate) Group By LeadID) LSL
				ON LD.LeadID = LSL.LeadID
				Where (@DivisionID is null OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0) AND
				LSL.LeadID IS NOT NULL
				Group By LD.SalesConsID) LD
ON DTA.StaffID = LD.SalesConsID

Update DTA
Set LastMonthTarget = UT.Quantity
From @DealsTargetActual DTA
Left Join UserTargets UT
ON DTA.UserID = UT.UserID
Where UT.Activity = 'Deal/Prospects'

Update DTA
Set LastFourTarget = UT.Quantity
From @DealsTargetActual DTA
Left Join (Select UserID, Quantity * 4 as Quantity, Activity From UserTargets) UT
ON DTA.UserID = UT.UserID
Where UT.Activity = 'Deal/Prospects'

Update DTA
Set LastsixTarget = UT.Quantity
From @DealsTargetActual DTA
Left Join (Select UserID, Quantity * 6 as Quantity, Activity From UserTargets) UT
ON DTA.UserID = UT.UserID
Where UT.Activity = 'Deal/Prospects'

Update DTA
Set LastTwelveTarget = UT.Quantity
From @DealsTargetActual DTA
Left Join (Select UserID, Quantity * 12 as Quantity, Activity From UserTargets) UT
ON DTA.UserID = UT.UserID
Where UT.Activity = 'Deal/Prospects'

Update @DealsTargetActual
Set LastMonthDiff = LastMonthTarget - LastMonthActual,
LastFourDiff = LastFourTarget - LastMonthActual,
LastsixDiff = LastsixTarget - LastsixActual,
LastTwelveDiff = LastTwelveTarget - LastTwelveActual

Select DTA.* From @DealsTargetActual DTA
Left Join Users U
ON DTA.UserID = U.UserID
Left Join Staff S
ON DTA.StaffID = S.StaffID
Where
CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,U.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
END
ELSE IF (@WidgetName = 'PropectWinPercent')
BEGIN
Select 
	CONVERT(float,ROUND(((CONVERT(decimal(18,2),A.[Count]) /	CONVERT(decimal(18,2),A.Total)) * 100),2)) as [Avg]
From (
	Select 
		Count(*) as [Count],
		TOT.Total
	From LeadDetails LD
	Left Join (Select MAX(StatusID) as StatusID, MAX([Date]) as [Date], LeadID From LeadStatusLog Where StatusID = @WonStatus Group By LeadID) LSL
	ON LD.LeadID = LSL.LeadID
	Left Join Staff S
	ON LD.SalesConsID = S.StafFID
	Left Join Users U
	ON S.StaffID = U.StaffID
	Cross Join (Select COUNT(LeadID) as [Total] From LeadDetails LD Where LD.StatusID <> @WonStatus OR LD.StatusID <> @LostStatus) TOT
	Where LSL.LeadID IS NOT NULL
	AND CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
	AND CAST(LSL.[Date] AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
	AND (@DivisionID is null OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
	AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
	AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,U.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
	Group By TOT.Total
) A
END
ELSE IF (@WidgetName = 'AvgProspectDuration')
BEGIN

Select 
	B.[TotalDiff] / [TotRecords] as [AvgPropectDuration]
From (
	Select 
		COUNT(A.LeadID) as [TotRecords],
		SUM([DateDiff]) as [TotalDiff]
	From (
			Select 
				LD.LeadID,
				DATEDIFF(day,WONL.Date,LD.DateCreated) as [DateDiff]
			From LeadDetails LD	
			Left Join (Select * From LeadStatusLog Where StatusID = @WonStatus) WONL
				ON LD.LeadID = WONL.LeadID
			Left Join Staff S
			ON LD.SalesConsID = S.StaffID
			Left Join Users U
			ON S.StaffID = U.StaffID
			Where WONL.LeadID IS NOT NULL
			AND CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
			AND CAST(WONL.[Date] AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
			AND (@DivisionID is null OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
			AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
			AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,U.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
			) A
	)B
END
ELSE IF (@WidgetName = 'NewProspectRate')
BEGIN

Select
	*
From (
	Select
		COUNT(LD.LeadID) as [NewProspects]
	From LeadDetails LD
	Left Join (
			Select MAX(StatusID) as StatusID, MAX(Date) as [Date], LeadID From LeadStatusLog LSL
			Left Join Lookup L
			ON LSL.StatusID = L.LookupID
			Where L.Class = 'LeadStatus'
			Group By LeadID) A
	ON LD.LeadID = A.LeadID
	Left Join Staff S
	ON LD.SalesConsID = S.StaffID
	Left Join Users U
	ON S.StaffID = U.StaffID
	Where A.LeadID IS NULL
	AND CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
	AND CAST(LD.[DateCreated] AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
	AND (@DivisionID is null OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
	AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
	AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,U.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)) B
CROSS JOIN (Select Count(LeadID) as [Total] From LeadDetails LD Left Join Staff S ON LD.SalesConsID = S.StaffID Left Join Users U ON S.StaffID = U.StaffID Where isDeal = 1
			AND CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
			AND CAST(LD.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
			AND (@DivisionID is null OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
			AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
			AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,U.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)) T
END
ELSE IF (@WidgetName = 'LeadsToProspectRatio')
BEGIN
Select 
	SUM(D.Leads) as [TotalLeads],
	SUM(D.Total) as [TotalConverted]
From (
		Select
			B.LEadID,
			B.Leads,
			C.DealID,
			ISNULL(C.Total,0) as [Total]
		From (
			Select
				LD.LeadID,
				COUNT(LD.LeadID) as [Leads]
			From LeadDetails LD
			Left Join (
					Select MAX(StatusID) as StatusID, MAX(Date) as [Date], LeadID From LeadStatusLog LSL
					Left Join Lookup L
					ON LSL.StatusID = L.LookupID
					Where L.Class = 'LeadStatus'
					Group By LeadID) A
			ON LD.LeadID = A.LeadID
			Left Join Staff S
			ON LD.SalesConsID = S.StaffID
			Left Join Users U
			ON S.StaffID = U.StaffID
			Where A.LeadID IS NOT NULL
			AND CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
			AND CAST(LD.[DateCreated] AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
			AND (@DivisionID is null OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
			AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
			AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,U.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
			Group By LD.LeadID) B
		Left JOIN (Select 
						LD.LeadID as [DealID],
						Count(A.LeadID) as [Total] 
					From LeadDetails LD 
					Left Join Staff S 
					ON LD.SalesConsID = S.StaffID 
					Left Join Users U 
					ON S.StaffID = U.StaffID 
					Left Join (Select MAX(StatusID) as StatusID, MAX(Date) as [Date], LeadID From LeadStatusLog LSL
								Left Join Lookup L
								ON LSL.StatusID = L.LookupID
								Where L.Class = 'DealStatus'
								Group By LeadID) A
					ON LD.LeadID = A.LeadID
					Where A.LeadID IS NOT NULL
					AND CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
					AND CAST(LD.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
					AND (@DivisionID is null OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
					AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
					AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,U.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
					Group By LD.LeadID) C
		ON B.LeadID = C.[DealID]) D
END

END
GO