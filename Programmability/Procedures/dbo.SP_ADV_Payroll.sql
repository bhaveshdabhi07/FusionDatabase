SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_ADV_Payroll]
(
@UserID bigint,
@DateFrom datetime,
@DateTo datetime,
@FilterDivsionIDs varchar(8000) = '',
@FilterReportCatgoryIDs varchar(8000) ='',
@FilterBusinessUnitIDs varchar(8000) = '',
@FilterUserIDs varchar(8000) = '',
@FilterProject varchar(8000) = '',
@FilterClient varchar(8000) = '',
@UsePayrollCost bit = 0
)
AS


--Created by : Freddy Schlechter
--Created date : 2020/05/11 09:00
--Last modified by : Bhavesh Dabhi
--Last modified : 2021/05/18 16:00
--Comments		: Added Tax Office as co code


--DECLARE @UserID as bigint = 25
--DECLARE @DateFrom as datetime = '2020/05/02 00:00:00.000'
--DECLARE @DateTo as datetime = '2020/05/08 23:59:59'
--DECLARE @FilterDivsionIDs  as varchar(8000) = ''
--DECLARE @FilterReportCatgoryIDs as varchar(8000) =''
--DECLARE @FilterBusinessUnitIDs as varchar(8000) = ''
--DECLARE @FilterUserIDs as varchar(8000) = ''
--DECLARE @FilterProject as varchar(8000) = ''
--DECLARE @FilterClient as varchar(8000) = ''
--DECLARE @UsePayrollCost as bit = 0


SET ANSI_WARNINGS OFF
SET NOCOUNT ON

--Create a calendar to use to calculate the days (ignore public holidays)
DECLARE @CurrentDate as date
DECLARE @Calendar TABLE
(
Calday datetime,
WorkDay int
)

SET @CurrentDate = CAST(@DateFrom as date)
WHILE @CurrentDate <= CAST(@DateTo as date)
BEGIN
INSERT INTO @Calendar (CalDay)
SELECT @CurrentDate
SET @CurrentDate = dateadd(d, 1, @CurrentDate)
END
UPDATE @Calendar
Set WorkDay = 1
Where DATEPART(dw,Calday) IN (2,3,4,5,6)


--Get the hours worked for each staff member during the date range
DECLARE @Temp TABLE
(
[StaffID] int,
[TaxRef] varchar(50),
[TaxOffice] varchar(500),
[UserID] int,
[ProjectCode] varchar(500),
[ProjectID] varchar(200),
[isContract] bit,
[BusUnit] Varchar(500),
[DivisionID] int,
[Division] varchar(4000),
[Name] varchar(500),
[isActive] bit,
[DateEmployed] datetime,
[EndDate] datetime,
[HrsPerDay]  decimal(18,2),
[Hrs] decimal(18,2),
[TSHrs] decimal(18,2),
[TSBillableHrs] decimal(18,2),
[TSNonBillableHrs] decimal(18,2),
[TSTimeOffHrs] decimal(18,2),
[TSTravelHrs] decimal(18,2)
)
INSERT INTO @Temp ([StaffID], [UserID],[isContract],[BusUnit],[DivisionID], [Division] ,[Name],[isActive],[DateEmployed],[EndDate],[HrsPerDay],[Hrs],ProjectID,[ProjectCode],[TaxRef],[TaxOffice])
SELECT
S.StaffID,
U.UserID,
S.isContract,
ISNULL(LBU.Value,'Not set'),
S.DepartmentID,
LD.Value as [Division],
ISNULL(S.Firstname,'') + ' ' +  ISNULL(S.Surname,'') as [Name],
S.isActive,
S.DateEmployed,
CASE WHEN ISNULL(S.isActive,0) = 0 THEN S.TerminationDate ELSE NULL END AS [EndDate],
MAX(LPD.HRSPerDay) AS [HrsPerDay],
MAX(LPD.HRS) AS [Hrs],
P.ProjectID,
P.ProjectNum,
S.TaxRefNo,
S.TaxOffice
FROM Projects P
Left Join Modules M
ON P.ProjectID = M.ProjectID
Left Join ModuleAssignees MA
ON M.ModuleID = MA.ModuleID
Left Join Staff S
ON MA.StaffID = S.StaffID
LEFT JOIN (Select S.StaffID,SUM(ISNULL(LPD.HoursPerDay,8)) as [HRS],MAX(ISNULL(LPD.HoursPerDay,8)) as HRSPerDay From Staff S
			LEFT JOIN (SELECT LeavedefaultID, HoursPerDay, WorkDays FROM LeaveProfileDetails) LPD
				ON isnull(S.LeaveProfileID,0) = isnull(LPD.LeavedefaultID,0)
			LEFT JOIN (SElect * From @Calendar Where WorkDay = 1) C
				ON CHARINDEX(CONVERT(VARCHAR,DATEPART(dw, C.Calday)), ISNULL(LPD.WorkDays, '2,3,4,5,6') ) > 0
			WHERE C.Calday >= isnull(S.DateEmployed,'1900/01/01')
				AND C.Calday <= (CASE WHEN ISNULL(S.isActive,0) = 0 THEN S.TerminationDate ELSE @DateTo END)
			GROUP BY S.StaffID) LPD
	ON S.StaffID = LPD.StaffID
LEFT JOIN Lookup LBU
ON isnull(S.JobDepartment,0) = isnull(LBU.LookupID,0)
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON isnull(S.StaffID,0) = isnull(U.StaffID ,0)
LEFT JOIN (SELECT LookupID, Value FROM Lookup) LD
ON isnull(S.Departmentid,0) = isnull(LD.LookupID ,0)
WHERE S.DepartmentID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)
AND (Charindex( ',' + convert(varchar,isnull( S.DepartmentID,0 )) +',' , ',' + @FilterDivsionIDs + ','  ) > 0 OR @FilterDivsionIDs ='')
AND (CharIndex( ',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @FilterBusinessUnitIDs + ',') > 0 OR @FilterBusinessUnitIDs = '' )
AND (Charindex( ',' + convert(varchar,isnull(U.UserId,0 )) +',' , ',' + @FilterUserIDs + ','  ) > 0 OR @FilterUserIDs = '')
AND (Charindex( ',' + convert(varchar,isnull(P.ProjectID,0 )) +',' , ',' + @FilterProject + ','  ) > 0 OR @FilterProject = '')

GROUP BY S.StaffID, U.UserID, S.isContract, LBU.Value, ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,''), S.isActive,
S.isContract, S.DateEmployed,CASE WHEN ISNULL(S.isActive,0) = 0 THEN S.TerminationDate ELSE NULL END,
S.Departmentid, LD.Value,P.ProjectNum,TaxRefNo,TaxOffice,P.ProjectID

--Get the actual timesheet hours logged
UPDATE @Temp
SET TSHrs = DA.[TSHours],
TSBillableHrs = DA.[TSBillableHours],
TSNonBillableHrs = DA.[TSNonBillableHours],
TSTimeOffHrs = DA.[TSTimeOffHours],
TSTravelHrs = DA.[TSTTravelHours]
FROM @Temp T
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON isnull(T.StaffID,0) = isnull(U.StaffID,0)
LEFT JOIN ( SELECT T.UserID,
round(sum(isnull(TSHours,0)),2) as [TSHours],
round(sum(CASE WHEN T.BillingStatusID = 0 THEN isnull(TSHours,0) ELSE 0 END),2) as [TSBillableHours],
round(sum(CASE WHEN T.BillingStatusID <> 0 THEN isnull(TSHours,0) ELSE 0 END),2) as [TSNonBillableHours],
round(sum(CASE WHEN T.[ModuleReportType] Like '%Leave%' THEN isnull(TSHours,0) ELSE 0 END),2) as [TSTimeOffHours],
round(sum(CASE WHEN T.[ModuleReportType] Like '%Travel%' THEN isnull(TSHours,0) ELSE 0 END),2) as [TSTTravelHours]
FROM (
--Timesheets not yet authorised
SELECT T1.DeveloperID as [UserID], T1.ProjectID, T1.ModuleID, T1.DevApptID, T1.Timesheetdate,
isnull(HoursDone,0) as [TSHours], isnull(NeedInvoice,0) as [BillingStatusID],MTRC.Value as [ModuleReportType]
FROM Timesheet T1  
LEFT JOIN (SELECT ModuleID, [Status], TimesheetReportCatID FROM Modules) M
ON M.ModuleID = T1.ModuleID
LEFT JOIN Lookup MTRC
ON M.TimesheetReportCatID = MTRC.LookupID
WHERE ISNULL(T1.TimesheetID, 0) NOT IN (SELECT ISNULL(TimesheetID, 0)  FROM TimesheetBilling)
AND CAST(T1.Timesheetdate as date) BETWEEN CAST(@DateFrom as date) AND CAST(@DateTo as date)

UNION ALL

--Timesheets already authorised
SELECT TB.UserID, TB.ProjectID, TB.ModuleID, T.DevApptID,TB.Timesheetdate,
isnull(TB.TotalHours,0) as [TSHours], isnull([BillingStatusID],0) as [BillingStatusID], MTRC.Value as [ModuleReportType]
FROM TimesheetBilling TB
LEFT JOIN (SELECT ModuleID, [Status], TimesheetReportCatID FROM Modules) M
ON M.ModuleID = TB.ModuleID
LEFT JOIN Lookup MTRC
ON M.TimesheetReportCatID = MTRC.LookupID
LEFT JOIN (SELECT TimesheetID, DevApptID FROM Timesheet) T ON TB.TimesheetID = T.TimesheetID
WHERE CAST(TB.Timesheetdate as date) BETWEEN CAST(@DateFrom as date) AND CAST(@DateTo as date)
) T
GROUP BY T.UserID
) DA
ON isnull(DA.UserId,0) = isnull(U.UserID,0)


--Final Report

SELECT 
--'0#' + '0'+ '#Timesheet' as [ID],[StaffID], [UserID],  [Business Unit],[Staff Member],  [Start Date], [Terminated Date], [Min. Hours], [Billable Hours], [Non-Billable Hours], [Time Off Hours],[Travel Hours] , [Total Hours], [Variance],[Overtime Hours], [Overtime Daily Avg.], [Time Utilization %],[Billable Ratio %]
TaxOffice AS [CoCode],
'' AS [BatchID],
ISNULL([TaxRef],StaffID) as [File],
ProjectCode as [TempStateCode],
SUM(ISNULL([Total Hours],0) - ISNULL([Overtime Hours],0) - ISNULL([Time Off Hours],0) - ISNULL([Travel Hours],0)) as [RegHours],
1 * SUM(ISNULL([Overtime Hours],0)) as [OTHours],
'TRA' as [Hours3Code],
SUM(ISNULL([Travel Hours],0)) as [Hours3Amount],
A.[Name]
FROM (
        SELECT
isnull(T.BusUnit,' Not set') as [Business Unit],
T.StaffID,
T.UserID,
T.TaxRef,
T.TaxOffice,
T.ProjectCode,
        T.[Name]   as [Name],
        CASE WHEN CAST(T.DateEmployed as date) BETWEEN CAST(@DateFrom as date) AND CAST(@DateTo as date) THEN convert(varchar,T.DateEmployed,111) END as [Start Date],
        CASE WHEN CAST(T.EndDate as date) BETWEEN CAST(@DateFrom as date) AND CAST(@DateTo as date) THEN convert(varchar,T.EndDate,111) END as [Terminated Date],
        CASE WHEN T.isContract = 1 THEN T.TSHrs  ELSE T.Hrs END as [Min. Hours],
        T.TSHrs as [Total Hours],
        T.TSHrs - CASE WHEN T.isContract = 1 THEN T.TSHrs ELSE T.Hrs END as [Variance],
        T.TSBillableHrs as [Billable Hours],
        T.TSNonBillableHrs as [Non-Billable Hours],
        T.TSTimeOffHrs as [Time Off Hours],
T.TSTravelHrs  as [Travel Hours],
CASE WHEN isnull(T.TSHrs,0) -  isnull(T.TSTimeOffHrs,0) - isnull(T.TSTravelHrs,0)  >  isnull(T.Hrs,0) AND  isnull(T.isContract,0) = 0 THEN
isnull(T.TSHrs,0) - isnull(T.Hrs,0) - isnull(T.TSTimeOffHrs ,0)- isnull(T.TSTravelHrs  ,0)
ELSE
0
END  as [Overtime Hours],
CASE WHEN isnull(T.TSHrs,0) -  isnull(T.TSTimeOffHrs,0) - isnull(T.TSTravelHrs,0)  > isnull( T.Hrs,0) AND  isnull(T.isContract,0) = 0 THEN
round((isnull(T.TSHrs,0) - isnull(T.Hrs,0)  - isnull(T.TSTimeOffHrs,0) - isnull(T.TSTravelHrs,0) ) * (T.HrsPerDay / T.Hrs) ,2)
ELSE
0
        END as [Overtime Daily Avg.],
CASE WHEN (CASE WHEN isnull(T.isContract,0) = 1 THEN T.TSHrs  ELSE T.Hrs END) <> 0  THEN  (isnull(T.TSHrs,0) / (CASE WHEN isnull(T.isContract,0) = 1 THEN T.TSHrs  ELSE T.Hrs END)) * 100.00 ELSE 0 END as [Time Utilization %],
CASE WHEN isnull(T.TSHrs,0) <> 0 THEN  (isnull(T.TSBillableHrs,0) / isnull(T.TSHrs,0)) * 100.00 ELSE 0 END as [Billable Ratio %]
        FROM @Temp T
        WHERE T.TSHrs is not null
		

) A
Group By ProjectCode,TaxRef,TaxOffice,StaffID,[Name]
ORDER BY   [ProjectCode]
GO