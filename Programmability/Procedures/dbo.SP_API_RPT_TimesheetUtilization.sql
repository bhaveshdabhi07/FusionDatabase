SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_API_RPT_TimesheetUtilization]
(
@UserID bigint,
@DateFrom datetime,
@DateTo datetime,
@FilterDivsionIDs varchar(8000) ,
@FilterReportCatgoryIDs varchar(8000) ,
@FilterBusinessUnitIDs varchar(8000) ,
@FilterUserIDs varchar(8000) ,
@FilterProject varchar(8000) ,
@FilterClient varchar(8000) ,
@UsePayrollCost bit = 0
)
WITH RECOMPILE
AS


--Created by		: Hal Fynn
--Created date		: 2019/12/18 16:24
--Last modified by	: Hal Fynn
--Last modified		: 2020/05/15 12:37


--Use internal parameters to stop SQL from Caching bad execution plans:
DECLARE @T_UserID as bigint = @UserID
DECLARE @T_DateFrom as datetime =@DateFrom
DECLARE @T_DateTo as datetime = @DateTo
DECLARE @T_FilterDivsionIDs  as varchar(8000) = @FilterDivsionIDs
DECLARE @T_FilterReportCatgoryIDs as varchar(8000) =@FilterReportCatgoryIDs
DECLARE @T_FilterBusinessUnitIDs as varchar(8000) = @FilterBusinessUnitIDs
DECLARE @T_FilterUserIDs as varchar(8000) = @FilterUserIDs
DECLARE @T_FilterProject as varchar(8000) = @FilterProject
DECLARE @T_FilterClient as varchar(8000) = @FilterClient
DECLARE @T_UsePayrollCost as bit = 0



SET ANSI_WARNINGS OFF
SET NOCOUNT ON

--Create a calendar to use to calculate the days (ignore public holidays)
DECLARE @CurrentDate as date 
DECLARE @Calendar TABLE
(
Calday datetime,
WorkDay int
)

SET @CurrentDate = @T_DateFrom
WHILE @CurrentDate <= @T_DateTo
BEGIN
	INSERT INTO @Calendar (CalDay)
	SELECT @CurrentDate 
	SET @CurrentDate = dateadd(d, 1, @CurrentDate)
END


--Get the hours worked for each staff member during the date range
IF OBJECT_ID('tempdb..#TempUtil') IS NOT NULL
    DROP TABLE #TempUtil


CREATE TABLE #TempUtil 
(
[StaffID] int,
[UserID] int,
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
INSERT INTO #TempUtil ([StaffID], [UserID],[isContract],[BusUnit],[DivisionID], [Division] ,[Name],[isActive],[DateEmployed],[EndDate],[HrsPerDay],[Hrs])
SELECT 
S.StaffID, 
U.UserID,
S.isContract, 
ISNULL(LBU.Value,'Not set'), 
S.DepartmentID,
LD.Value as [Division],
ISNULL(S.Firstname,'') + ' '+  ISNULL(S.Surname,'') as [Name],
S.isActive,
S.DateEmployed,
CASE WHEN ISNULL(S.isActive,0) = 0 THEN S.TerminationDate ELSE NULL END AS [EndDate],
ISNULL(LPD.HoursPerDay,8) AS [HrsPerDay],
SUM(ISNULL(LPD.HoursPerDay,8)) AS [Hrs]
FROM Staff S
LEFT JOIN (SELECT LeavedefaultID, HoursPerDay, WorkDays FROM LeaveProfileDetails) LPD
	ON isnull(S.LeaveProfileID,0) = isnull(LPD.LeavedefaultID,0)
LEFT JOIN @Calendar C
	ON CHARINDEX(CONVERT(VARCHAR,DATEPART(dw, C.Calday)), ISNULL(LPD.WorkDays, '2,3,4,5,6') ) > 0
LEFT JOIN Lookup LBU 
	ON isnull(S.JobDepartment,0) = isnull(LBU.LookupID,0)
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
	ON isnull(S.StaffID,0) = isnull(U.StaffID ,0)
LEFT JOIN (SELECT LookupID, Value FROM Lookup) LD
	ON isnull(S.Departmentid,0) = isnull(LD.LookupID ,0)
WHERE 
C.Calday >= isnull(S.DateEmployed,'1900/01/01')
AND C.Calday <= (CASE WHEN ISNULL(S.isActive,0) = 0 THEN isnull(S.TerminationDate, getdate()) ELSE @T_DateTo END) 
AND isnull(S.DepartmentID,0) IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @T_UserID)
AND (Charindex( ',' + convert(varchar,isnull( S.DepartmentID,0 )) +',' , ',' + @T_FilterDivsionIDs + ','  ) > 0 OR @T_FilterDivsionIDs ='')
AND (CharIndex( ',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @T_FilterBusinessUnitIDs + ',') > 0 OR @T_FilterBusinessUnitIDs = '' )
AND (Charindex( ',' + convert(varchar,isnull(U.UserId,0 )) +',' , ',' + @T_FilterUserIDs + ','  ) > 0 OR @T_FilterUserIDs = '')

GROUP BY S.StaffID, U.UserID, S.isContract, LBU.Value, ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,''), S.isActive,
S.isContract, S.DateEmployed, CASE WHEN ISNULL(S.isActive,0) = 0 THEN S.TerminationDate ELSE NULL END,
ISNULL(LPD.HoursPerDay, 8), S.Departmentid, LD.Value 

--Get the actual timesheet hours logged
DECLARE @TempTotalHrs as TABLE
(
[UserID] Bigint,
[TSHours] float,
[TSBillableHours] float,
[TSNonBillableHours] float,
[TSTimeOffHours] float,
[TSTTravelHours] float
)
INSERT INTO @TempTotalHrs
SELECT T.UserID, 
		round(sum(isnull(TSHours,0)),2) as [TSHours],
		round(sum(CASE WHEN T.BillingStatusID = 0 THEN isnull(TSHours,0) ELSE 0 END),2) as [TSBillableHours],
		round(sum(CASE WHEN T.BillingStatusID <> 0 THEN isnull(TSHours,0) ELSE 0 END),2) as [TSNonBillableHours],
		round(sum(CASE WHEN T.[ModuleReportType] Like '%Leave%' THEN isnull(TSHours,0) ELSE 0 END),2) as [TSTimeOffHours],
		round(sum(CASE WHEN T.[ModuleReportType] Like '%Travel%' THEN isnull(TSHours,0) ELSE 0 END),2) as [TSTTravelHours]
		FROM (			
				--Timesheets not yet authorised
				SELECT  T1.DeveloperID as [UserID],
				sum(isnull(HoursDone,0)) as [TSHours], isnull(NeedInvoice,0) as [BillingStatusID],MTRC.Value as [ModuleReportType]
				FROM Timesheet T1  
				LEFT JOIN (SELECT ModuleID, [Status], TimesheetReportCatID FROM Modules) M
					ON isnull(M.ModuleID,0) = isnull(T1.ModuleID,0)
				LEFT JOIN Lookup MTRC
					ON isnull(M.TimesheetReportCatID,0) = isnull(MTRC.LookupID,0)			
				WHERE ISNULL(T1.TimesheetID, 0) NOT IN (SELECT ISNULL(TimesheetID, 0)  FROM TimesheetBilling)
				AND isnull(T1.Timesheetdate, '2000/01/01') BETWEEN @T_DateFrom AND @T_DateTo	
				GROUP BY T1.DeveloperID, isnull(NeedInvoice,0),MTRC.Value
				
				UNION ALL
											
				--Timesheets already authorised
				SELECT  TB.UserID, 
				sum(isnull(TB.TotalHours,0)) as [TSHours], isnull([BillingStatusID],0) as [BillingStatusID], MTRC.Value as [ModuleReportType]
				FROM TimesheetBilling TB
				LEFT JOIN (SELECT ModuleID, [Status], TimesheetReportCatID FROM Modules) M
					ON isnull(M.ModuleID,0) = isnull(TB.ModuleID,0)
				LEFT JOIN Lookup MTRC
					ON isnull(M.TimesheetReportCatID,0) = isnull(MTRC.LookupID,0)
				LEFT JOIN (SELECT TimesheetID, DevApptID FROM Timesheet) T ON TB.TimesheetID = T.TimesheetID
				WHERE 	isnull(TB.Timesheetdate,'2000/01/01') BETWEEN @T_DateFrom AND @T_DateTo
				GROUP BY  TB.UserID,isnull([BillingStatusID],0), MTRC.Value
			) T		
		GROUP BY T.UserID


UPDATE #TempUtil SET
TSHrs = DA.[TSHours],
TSBillableHrs = DA.[TSBillableHours],
TSNonBillableHrs = DA.[TSNonBillableHours],
TSTimeOffHrs = DA.[TSTimeOffHours],
TSTravelHrs = DA.[TSTTravelHours] 
FROM #TempUtil T
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
	ON isnull(T.StaffID,0) = isnull(U.StaffID,0)
LEFT JOIN @TempTotalHrs DA
	ON isnull(DA.UserId,0) = isnull(U.UserID,0)



--Final Report

SELECT '0#' + '0'+ '#Timesheet' as [ID],[StaffID], [UserID],  [Business Unit],[Staff Member],  [Start Date], [Terminated Date], [Min. Hours], [Billable Hours], [Non-Billable Hours], [Time Off Hours],[Travel Hours] , [Total Hours], [Variance],[Overtime Hours], [Overtime Daily Avg.], [Time Utilization %],[Billable Ratio %]

FROM (
        SELECT 
		isnull(T.BusUnit,' Not set') as [Business Unit],
		T.StaffID,
		T.UserID,
        T.[Name]   as [Staff Member], 
        CASE WHEN T.DateEmployed BETWEEN @T_DateFrom AND @T_DateTo THEN convert(varchar,T.DateEmployed,111) END as [Start Date], 
        CASE WHEN T.EndDate BETWEEN @T_DateFrom AND @T_DateTo THEN convert(varchar,T.EndDate,111) END as [Terminated Date], 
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
        FROM #TempUtil T
        WHERE T.TSHrs is not null

) A
ORDER BY   [Staff Member]

DROP TABLE #TempUtil
SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO