SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_RPT_Project_Summary_Detail] (@StartDate DateTime, @EndDate DateTime, @ProjectID int, @CurrentUserID int)
AS

--Created by		:	Hal Fynn
--Created date		:	2016/11/14 16:15
--Last modified by	:	Hal Fynn
--Last modified		:	2018/08/22 08:12

/*
DECLARE @StartDate as DateTime
DECLARE @EndDate as DateTime
DECLARE @ProjectID as Int
SET @StartDate = '2017/07/31'
SET @EndDate = '2017/08/27'
SET @ProjectID = 2711
*/

SET NOCOUNT ON
SET ANSI_WARNINGS OFF


--Ensure website-passed date is correct:
SET @EndDate = dateadd(day,1,convert(varchar,@EndDate,111))


--Pre-populate the GL table
--EXEC [SP_Acc_GL_Population] @StartDate, @EndDate


--Work out the time split between the different projects during the different months
--(Exlude any Overhead projects since their time would be proportionally split with the other projects anyway)
DECLARE @TSSplitData Table
(
[TSDate] datetime,
[ProjectHrs] float,
[LeaveHrs] float,
[EarnedValue] float,
[EarnedValueHrs] float,
[ValueNotBilled] float,
[ProjectID] int,
[StaffID] int,
[HrsBilled] float,
[Entityid] int,
[CTCPerHour] float,
[HrlOHCost] float
)
--Only want authorised timesheets.
INSERT INTO @TSSplitData
SELECT
convert(varchar,TB.TimesheetDate,111),
(isnull(TB.TotalHours,0)) as [ProjectHours],
CASE WHEN LRC.custValue is not null THEN (isnull(TB.TotalHours,0)) ELSE 0 END as [LeaveHours],
(CASE WHEN TB.LineStatusID = 5 THEN isnull(TB.TotalHours,0) * isnull(OverrideRate,0)  ELSE 0 END) as [EarnedValue],
(CASE WHEN TB.LineStatusID = 5 THEN isnull(TB.TotalHours,0) ELSE 0 END) as [EarnedValueHrs],
(CASE WHEN isnull(TB.BillingStatusID,0) <> 0 OR isnull(TB.IsComplete,0) <> 1 THEN isnull(TB.TotalHours,0) * isnull(OverrideRate,0)  ELSE 0 END) as [ValueNotBilled],
TB.ProjectID,
U.StaffID,
(CASE WHEN isnull(TB.BillingStatusID,0) = 0 AND isnull(isComplete,0) = 1 THEN isnull(TB.TotalHours,0) ELSE 0 END) as [HoursBilled],
TB.Entityid,
isnull(SCTC.EstHourlyCost  ,S.CosttoCompany ) as [CostToCompanyPerHour],[HrlyOHCost]
FROM TimesheetBilling TB
LEFT JOIN (SELECT ModuleID, TimesheetReportCatID  FROM Modules) M
ON TB.ModuleID = M.ModuleID
LEFT JOIN (SELECT ProjectID, JobDepartmentID FROM Projects) P
ON TB.ProjectID= P.ProjectID
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON TB.UserID = U.USerID
LEFT JOIN (SELECT StaffID, CosttoCompany  FROM Staff) S
ON U.StaffID = S.StaffID
LEFT JOIN (SELECT StaffID, ValidFrom , ValidTo, EstHourlyCost, AnnualOverheadCosts / CASE WHEN isnull(EstWorkHours,0) <>0 THEN EstWorkHours ELSE 1 END as [HrlyOHCost]  FROM StaffCost ) SCTC
ON S.StaffID = SCTC.StaffID AND TB.TimesheetDate BETWEEN SCTC.ValidFrom AND SCTC.ValidTo
LEFT JOIN (SELECT top 1 CustValue  FROM CRMSetup where variable like 'LeaveReportCategory')  LRC
ON M.TimesheetReportCatID = LRC.custValue
WHERE TB.TimesheetDate < @EndDate
AND isnull(P.JobDepartmentID,0) NOT IN (SELECT isnull(JobDepartmentID,0) FROM OverheadJobDepartment)
AND (ISNULL(@ProjectID,0) = 0 OR TB.ProjectID = @ProjectID)


--Get the total number of non-overhead hours each user worked per month
DECLARE  @Split TABLE
(
[TSYear] int,
[TSMonth] int,
[TotalHrsForMonth] float,
[StaffID] int,
[UserID] int
)
INSERT INTO @Split
SELECT year(TS.TimesheetDate) as [TSYear], month(TS.TimesheetDate) as [TSMonth], sum(TS.TotalHours ), u.StaffID, TS.UserID
FROM
TimeSheetBilling TS
LEFT JOIN (SELECT ProjectID, JobDepartMentID FROM Projects)P
ON TS.ProjectID = P.ProjectID
LEFT JOIN (SELECT JobDepartmentID  FROM OverheadJobDepartment) OJD
ON P.JobDepartmentID = OJD.JobDepartmentID
LEFT JOIN (SELECT UserID ,StaffID FROM USers ) U
ON TS.UserID = U.UserID
WHERE TimesheetDate < DateAdd(Month,1,@EndDate)
AND OJD.JobDepartmentID is null
AND (ISNULL(@ProjectID,0) = 0 OR TS.ProjectID = @ProjectID)
GROUP BY  year(TimesheetDate), month(TimesheetDate), U.StaffID, TS.UserID


/*
--Calculate the ratio of hours spent between different projects for each user for each month
DECLARE  @Split TABLE
(
TSYear int,
TSMonth int,
[PercOfHrsForMonth] float,
[TotalHrsForMonth] float,
StaffID int,
ProjectID int,
EntityID int
)
INSERT INTO @Split
SELECT year(TS.TimesheetDate) as [TSYear], month(TS.TimesheetDate) as [TSMonth], (sum(isnull(TS.TotalHours  ,0)) / [TotalHrs]) as [PercOfHrsForMonth],sum(TS.TotalHours ), U.StaffID, TS.ProjectID , TS.EntityID  
FROM
TimeSheetBilling TS
LEFT JOIN ( SELECT year(TimesheetDate ) as [TSYear], month(TimesheetDate) as [TSMonth], sum(isnull(TotalHours ,0)) as [TotalHrs], UserID  
FROM TimeSheetBilling TB
LEFT JOIN (SELECT ProjectID, JobDepartMentID FROM Projects)P
ON TB.ProjectID = P.ProjectID
LEFT JOIN (SELECT JobDepartmentID  FROM OverheadJobDepartment) OJD
ON P.JobDepartmentID = OJD.JobDepartmentID
WHERE TimesheetDate < DateAdd(Month,1,@EndDate)
AND OJD.JobDepartmentID is null
GROUP BY  year(TimesheetDate), month(TimesheetDate), UserID ) TSS
ON  year(TS.TimesheetDate) = TSS.TSYear AND  month(TS.TimesheetDate) = TSS.TSMonth AND TS.UserID = TSS.UserID  
LEFT JOIN (SELECT UserID ,StaffID FROM USers ) U
ON TS.UserID = U.UserID
LEFT JOIN (SELECT ProjectID, JobDepartMentID FROM Projects)P
ON TS.ProjectID = P.ProjectID
LEFT JOIN (SELECT JobDepartmentID  FROM OverheadJobDepartment) OJD
ON P.JobDepartmentID = OJD.JobDepartmentID
WHERE
TimesheetDate < DateAdd(Month,1,@EndDate)
AND OJD.JobDepartmentID is null
GROUP BY  year(TS.TimesheetDate), month(TS.TimesheetDate), U.StaffID, TS.ProjectID, TSS.[TotalHrs], TS.EntityID


--Take the hours allocated to "Overhead" projects and split them amoungst non-overhead projects
INSERT INTO @TSSplitData
SELECT
convert(varchar,TB.TimesheetDate,111),
(isnull(TB.TotalHours,0)) * Split.[PercOfHrsForMonth]  as [ProjectHours],
(CASE WHEN TB.LineStatusID = 5 THEN isnull(TB.TotalHours,0) * isnull(OverrideRate,0)  ELSE 0 END) as [EarnedValue],
(CASE WHEN TB.LineStatusID = 5 THEN isnull(TB.TotalHours,0) ELSE 0 END) as [EarnedValueHrs],
(CASE WHEN isnull(TB.BillingStatusID,0) <> 0 OR isnull(TB.IsComplete,0) <> 1 THEN isnull(TB.TotalHours,0) * Split.[PercOfHrsForMonth] * isnull(OverrideRate,0)  ELSE 0 END) as [ValueNotBilled],
Split.ProjectID,
Split.StaffID,
(CASE WHEN isnull(TB.BillingStatusID,0) = 0 AND isnull(isComplete,0) = 1 THEN isnull(TB.TotalHours,0) * [PercOfHrsForMonth] ELSE 0 END) as [HoursBilled],
Split.Entityid,
isnull(SCTC.EstHourlyCost  ,S.CosttoCompany ) as [CostToCompanyPerHour],[HrlyOHCost]
FROM TimesheetBilling TB
LEFT JOIN (SELECT ProjectID, JobDepartmentID FROM Projects) P
ON TB.ProjectID= P.ProjectID
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON TB.UserID = U.USerID
LEFT JOIN (SELECT StaffID, CosttoCompany  FROM Staff) S
ON U.StaffID = S.StaffID
LEFT JOIN (SELECT StaffID, ValidFrom , ValidTo, EstHourlyCost , AnnualOverheadCosts / CASE WHEN isnull(EstWorkHours,0) <>0 THEN EstWorkHours ELSE 1 END as [HrlyOHCost] FROM StaffCost ) SCTC
ON S.StaffID = SCTC.StaffID AND TB.TimesheetDate BETWEEN SCTC.ValidFrom AND SCTC.ValidTo
LEFT JOIN (SELECT * FROM @Split) Split
ON year(TB.TimesheetDate) = Split.TSYear and month(TB.TimesheetDate) = Split.TSmonth AND S.StaffID = Split.StaffID
WHERE TB.TimesheetDate <= @EndDate
AND isnull(P.JobDepartmentID,0)  IN (SELECT isnull(JobDepartmentID,0) FROM OverheadJobDepartment)
AND Split.StaffID is not null
*/



DECLARE @Trans TABLE
(
[DateCompleted] datetime,
[RevenueAmt] float,
[RevenueForeignAmt] float,
[CostAmt] float,
[CostForeignAmt] float,
[Currency] varchar(20),
[ROE] Float,
[ProjectID] int,
[JobDepartmentID] int,
[SOAmt] float,
[Type] varchar(100)
)
INSERT INTO @Trans([DateCompleted],[RevenueAmt],[RevenueForeignAmt],[CostAmt],[CostForeignAmt],[Currency],[ROE],[ProjectID],[JobDepartmentID],[Type],[SOAmt])
SELECT A.*,   CASE WHEN isnull(SO.[SOExVAT],0)  > 0 THEN  isnull(SO.[SOExVAT],0) ELSE CE.[CEExVAT]  END  FROM (

--GL Project Revenue
SELECT
GL.DateCompleted,
isnull(Cr,0) - isnull(Dr,0) as [RevenueAmt],
isnull(ForeignCr,0) - isnull(ForeignDr,0) as [RevenueForeignAmt],
0 as [CostAmt],0 as [CostForeignAmt],
GL.Currency,
GL.ROE,
GL.ProjectID,
P.JobDepartmentID,
'GLIncome' as [Type]
FROM AccGL GL
LEFT JOIN (SELECT ProjectID, JobDepartmentID FROM Projects  ) P
ON GL.ProjectID = P.ProjectID
WHERE GL.[Type] in ('INCOME', 'OTHER INCOME')
AND GL.Doc Not IN ('Payroll')
AND GL.ProjectID is not null
AND GL.DateCompleted < @EndDate
AND (ISNULL(@ProjectID,0) = 0 OR GL.ProjectID = @ProjectID)


UNION ALL

--GL Project Costs (Except Payroll Costs)
SELECT
GL.DateCompleted,
0,0,
isnull(Dr,0) - isnull(Cr,0) as [CostAmt],
isnull(ForeignDr,0) - isnull(ForeignCr,0) as [CostForeignAmt],
GL.Currency,
GL.ROE,
GL.ProjectID,
P.JobDepartmentID,
'GLCost'
FROM AccGL GL
LEFT JOIN (SELECT ProjectID, JobDepartmentID FROM Projects  ) P
ON GL.ProjectID = P.ProjectID
WHERE GL.[Type] in ('EXPENSE', 'COST OF SALES')
AND GL.Doc Not IN ('Payroll')
AND GL.ProjectID is not null
AND GL.DateCompleted < @EndDate
AND (ISNULL(@ProjectID,0) = 0 OR GL.ProjectID = @ProjectID)

UNION ALL

--Empty set so table is still populated even if no financial transactions have occured
SELECT distinct
'1900/01/01',
0 as [RevenueAmt],
0 as [RevenueForeignAmt],
0 as [CostAmt],0 as [CostForeignAmt],
isnull(P.Currency ,'R'),
1 as [ROE],
P.ProjectID,
P.JobDepartmentID,
null as [Type]
FROM Projects P


/* UNION ALL


--Project-specific payroll items
SELECT  
P.DatePaid,
0,0,
PE.Amount * isnull(P.ROE,1)  as [CostAmt],
PE.Amount  as [CostForeignAmt],
P.Currency,
P.ROE,
PE.ProjectID,
Proj.JobDepartmentID,
'PayrollPyarollCost'
FROM AccPayroll P
LEFT JOIN (
SELECT DocID, StockID, Amount, ProjectID FROM AccPayrollEarnings WHERE isnull(ProjectID,0) <> 0
UNION ALL
SELECT DocID, StockID, Amount, ProjectID FROM AccPayrollDeductions WHERE isnull(ProjectID,0) <> 0
) PE
ON P.DocID = PE.DocID
LEFT JOIN (SELECT ProjectID, JobDepartmentID From Projects) Proj
ON PE.ProjectID = Proj.ProjectID
WHERE P.DocStatus = 'Completed'
AND PE.ProjectID is not null
AND P.DatePaid < @EndDate
*/

UNION ALL

SELECT
SCO.Period  as [Date],
0 as [RevenueAmt], 0 as [RevenueForeignAmt],
((isnull(P.ROE,1) * SCO.OverheadAmtPerPerson ) / SD.TotalHrsForMonth) * [ProjectHrs]  as [HourlyOHCost],
((SCO.OverheadAmtPerPerson ) / SD.TotalHrsForMonth) * [ProjectHrs]  as [HourlyOHCostForeignAmt],
P.Currency,
P.ROE,
P.ProjectID,
P.JobDepartmentID,
'OverheadCost'
FROM StaffCostOverhead SCO
LEFT JOIN (SELECT * FROM @Split )  SD
ON Month(SCO.Period) = SD.[TSMonth] AND  Year(SCO.Period) = SD.[TSYear]
LEFT JOIN  (SELECT StaffID,ProjectID, Sum(ProjectHrs ) as [ProjectHrs], Month(TSDate) as [TSMonth], Year(TSDate) as [TSYear]  FROM @TSSplitData Group BY staffid,ProjectID, Month(TSDate), year(TSDate)) TS
ON SD.StaffID = TS.StaffID  AND SD.TSMonth = TS.TSMonth AND SD.TSYear = TS.TSYear
LEFT JOIN (SELECT ProjectID, JobDepartmentID, Currency,ROE FROM Projects) P
ON TS.ProjectID = P.ProjectID
WHERE SCO.Period  < dateadd(month,1,@EndDate)
AND P.ProjectID is not null


) A
LEFT JOIN (SELECT ProjectID, EntityID, ProjectStateID  FROM Projects) P
ON isnull(A.ProjectID,0) = isnull(P.ProjectID ,0)
LEFT JOIN ( SELECT isnull(DD.ProjectID, DM.ProjectID) as [ProjectID], Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (1+ isnull(HandlingFeePerc,0) /100 )) as [SOExVAT]
FROM DEBTOR_DETAIL DD
LEFT JOIN (SELECT DocID , DocStatus,DocType, ProjectID FROM DEBTOR_MASTER WHERE  DateCompleted < @EndDate) DM
ON DD.DocID = DM.DocID
WHERE isnull(ComponentOfLineID,0) = 0
AND DM.DocType = 'Sales Order'
AND DM.DocStatus in ('Completed', 'Accepted')
Group by isnull(DD.ProjectID, DM.ProjectID)) SO
ON isnull(A.ProjectID,0) = isnull(SO.ProjectID ,0)
LEFT JOIN ( SELECT DM.ProjectID , Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (1+ isnull(HandlingFeePerc,0) /100 )) as [CEExVAT]
FROM COST_ESTIMATE_DETAIL DD
LEFT JOIN (SELECT DocID , DocStatus, ProjectID, Entityid FROM COST_ESTIMATE_MASTER /*WHERE  DateCompleted < @EndDate*/ ) DM
ON DD.DocID = DM.DocID
LEFT JOIN (SELECT distinct ProjectID, DocID FROM ProjectBudgetQuotes ) PQ
ON DD.DocID = PQ.DocID AND isnull(DD.ProjectID, DM.ProjectID) = PQ.ProjectID
WHERE isnull(ComponentOfLineID,0) = 0
AND DM.DocStatus in ('Completed', 'Accepted')
AND PQ.DocID is null
Group by  DM.ProjectID ) CE
ON isnull(P.ProjectID,0) = isnull(CE.ProjectID ,0)
WHERE
A.ProjectID = @ProjectID


SELECT
--PROJECT SUMMARY
RPT.ProjectID,
RPT.Project,
RPT.ProjectManager,
RPT.JobDepartment,
convert(varchar,RPT.InceptionDate,103) as [InceptionDate],
convert(varchar,RPT.EndDate,103) as [EndDate],
cast(ceiling(DateDiff(day, RPT.InceptionDate, RPT.EndDate) /31.0) as int) as [ContractTerm],
Cast(sum(isnull(RPT.[ContractValue],0)) as money) as [ContractValue],
Cast(CASE WHEN DateDiff(Day, RPT.InceptionDate, RPT.EndDate) <> 0 THEN cast(DateDiff(Day, RPT.InceptionDate, dateadd(day,-1,@EndDate) ) as float) / cast(DateDiff(Day, RPT.InceptionDate, RPT.EndDate) as float) ELSE 0.00 END *100 as money) as [PercentageElapsed],
Cast(CASE WHEN DateDiff(Day, RPT.InceptionDate, RPT.EndDate) <> 0 THEN cast(DateDiff(Day, RPT.InceptionDate,  dateadd(day,-1,@EndDate) ) as float) / cast(DateDiff(Day, RPT.InceptionDate, RPT.EndDate) as float) ELSE 0.00 END * sum(isnull(RPT.[ContractValue],0)) as money) as [ElapsedPercentageValue],
--HOURS IN SELECTED PERIOD
Cast(sum(isnull(RPT.BilledInPeriod,0)) as money) as [BilledInPeriod],
Cast(sum(isnull(RPT.ProjectBilledToDate,0)) as money) as [ProjectBilledToDate],
Cast(CASE WHEN sum(isnull(RPT.[ContractValue],0)) <> 0 THEN sum(isnull(RPT.BilledInPeriod,0)) / sum(isnull(RPT.[ContractValue],0)) ELSE 0 END *100 as Money) as [PercentageBilled],
Cast(CASE WHEN (sum(isnull(RPT.[TotalProjectHrsInPeriod] ,0)) - sum(isnull(RPT.HrsBilledInPeriod ,0))) <> 0 THEN
( (sum(isnull(RPT.HrsBilledInPeriod ,0))+ sum(isnull(RPT.EarnedValueInPeriod ,0)))   /   (sum(isnull(RPT.[TotalProjectHrsInPeriod] ,0)) - sum(isnull(RPT.HrsBilledInPeriod ,0))) ) * 100  
ELSE 0 END as money) as [RecoveryRatio],
Cast(sum(isnull(RPT.[TotalProjectHrsInPeriod]  ,0)) as money) as [HrsSpent],
Cast(sum(isnull(RPT.HrsBilledInPeriod ,0)) as money) as [HrsBilled],
Cast(sum(isnull(RPT.[TotalProjectHrsInPeriod] ,0)) - sum(isnull(RPT.HrsBilledInPeriod ,0)) as money) as [HrsNotBilled],
Cast(sum(isnull(RPT.[ValueNotBilledInPeriod],0)) as money) as [ValueNotBilled],
Cast(sum(isnull(RPT.EarnedValueInPeriod ,0)) as money) as [EarnedValue],
Cast(sum(isnull(RPT.EarnedValueHrsInPeriod ,0)) as money) as [EarnedValueHrs],
--COSTS TO DATE
Cast(sum(isnull(RPT.[CTCToDate],0) + isnull(RPT.[OverheadCostToDate],0)) as money) as [StaffInclInfraCost],
Cast(sum(isnull(RPT.[OverheadCostToDate],0)) as money) as [InfraCost],
0 as [BonusCost],
Cast(sum(isnull(RPT.[GLCostToDate],0)) as money) as [OtherCost],
Cast(sum(isnull(RPT.[TotalCostToDate],0)) as money) as [ProjectCostToDate],
--COSTS IN PERIOD
Cast(sum(isnull(RPT.[CTCInPeriod],0)) as money) as [StaffCostInPeriod],
Cast(sum(isnull(RPT.[CTCInPeriod],0) + isnull(RPT.[OverheadCostInPeriod],0)) as money) as [StaffInclInfraCostInPeriod],
Cast(sum(isnull(RPT.[OverheadCostInPeriod],0)) as money) as [InfraCostInPeriod],
--PROFITS TO DATE
Cast(sum(isnull(RPT.BilledInPeriod,0)) - sum(isnull(RPT.TotalCostInPeriod,0)) as money) as [ProfitInPeriod],
--Cast(sum(isnull(RPT.ProjectBilledToDate,0)) - sum(isnull(RPT.TotalCostToDate ,0)) as money) as [ProfitToDate],
Cast(sum(isnull(RPT.BilledInPeriod,0)) - sum(isnull(RPT.TotalCostInPeriod,0)) as money) as [ProfitToDate], /*This is  actually PROFIT IN PERIOD*/
--Cast(CASE WHEN sum(isnull( RPT.TotalCostToDate,0)) <> 0 THEN  (sum(isnull(RPT.ProjectBilledToDate,0)) - sum(isnull(RPT.TotalCostToDate ,0)))  / sum(isnull( RPT.ProjectBilledToDate,0)) ELSE 0 END * 100  as money) as  [ProfitMargin],
--Cast(CASE WHEN sum(isnull( RPT.TotalCostInPeriod,0)) <> 0 THEN  (sum(isnull(RPT.BilledInPeriod,0)) - sum(isnull(RPT.TotalCostInPeriod ,0)))  / sum(isnull( RPT.TotalCostInPeriod,0)) ELSE 0 END * 100  as money) as  [ProfitMargin] /*This is  actually OPERATING MARGIN*/,
Cast(CASE WHEN sum(isnull( RPT.BilledInPeriod,0)) <> 0 THEN  (sum(isnull(RPT.BilledInPeriod,0)) - sum(isnull(RPT.TotalCostInPeriod ,0)))  / sum(isnull( RPT.BilledInPeriod,0)) ELSE 0 END * 100  as money) as  [ProfitMargin] ,
Cast(CASE WHEN sum(isnull(RPT.[TotalProjectHrsInPeriod] ,0))  - sum(isnull(RPT.[TotalLeaveHrsInPeriod],0)) <> 0 THEN  sum(isnull([TotalCostInPeriod],0)) / (sum(isnull(RPT.[TotalProjectHrsInPeriod] ,0))  - sum(isnull(RPT.[TotalLeaveHrsInPeriod],0))) ELSE 0 END as money) AS [AvgHourlyCost],
Cast(CASE WHEN sum(isnull(RPT.[TotalProjectHrsInPeriod],0))  <> 0 THEN  sum(isnull([TotalCostInPeriod],0)) / sum(isnull(RPT.[TotalProjectHrsInPeriod],0))  ELSE 0 END as money) AS [AvgHourlyCostInclLeave],
Cast(CASE WHEN sum(isnull(RPT.[TotalProjectHrsInPeriod] ,0)) <> 0 THEN  sum(isnull(RPT.BilledInPeriod,0)) / sum(isnull(RPT.HrsBilledInPeriod,0)) ELSE 0 END as money) AS [AvgHourlyBilled],
Cast(CASE WHEN sum(isnull(RPT.HrsBilledInPeriod ,0)) <> 0 THEN  sum(isnull(RPT.BilledInPeriod,0)) / sum(isnull(RPT.HrsBilledInPeriod,0)) ELSE 0 END as money) AS [ProjectRate],
Cast(CASE WHEN sum(isnull(RPT.[TotalProjectHrsInPeriod],0))  <> 0 THEN   sum(isnull(RPT.BilledInPeriod,0)) / sum(isnull(RPT.[TotalProjectHrsInPeriod],0)) END as money) as [RecoveryRate]
FROM (
SELECT
T.ProjectID,
isnull(ProjectNum + ' - ','') + P.ProjectName as [Project],
LJD.Value as [JobDepartment],
P.DateStart as [InceptionDate],
P.DateEnd as [EndDate],
(isnull(T.SOAmt,0)) as [ContractValue],
sum(CASE WHEN T.DateCompleted >= @StartDate THEN isnull(T.[RevenueAmt],0) ELSE 0 END) as [BilledInPeriod],
sum(isnull(T.[RevenueAmt],0)) as [ProjectBilledToDate],
(isnull(TSSD.[TotalProjectHrsInPeriod],0)) as [TotalProjectHrsInPeriod],
(isnull(TSSD.[TotalProjectHrsToDate],0)) as [TotalProjectHrsToDate],
(isnull(TSSD.[TotalLeaveHrsInPeriod],0)) as [TotalLeaveHrsInPeriod],
(isnull(TSSD.[TotalLeaveHrsToDate],0)) as [TotalLeaveHrsToDate],
(isnull(TSSD.[HrsBilledInPeriod],0)) as [HrsBilledInPeriod],
(isnull(TSSD.[HrsBilledToDate],0)) as [HrsBilledToDate],
(isnull([EarnedValueInPeriod] ,0)) as [EarnedValueInPeriod],
(isnull([EarnedValueHrsInPeriod] ,0)) as [EarnedValueHrsInPeriod],
(isnull([ValueNotBilledInPeriod],0)) as [ValueNotBilledInPeriod],
isnull([CTCInPeriod],0) as [CTCInPeriod],
sum(CASE WHEN T.DateCompleted >= @StartDate THEN isnull(T.[CostAmt],0) ELSE 0 END) + [CTCInPeriod]  as [TotalCostInPeriod],
sum(isnull(T.[CostAmt],0)) +(isnull([CTCToDate] ,0))  as [TotalCostToDate],
(isnull([CTCToDate],0)) as  [CTCToDate],
sum(CASE WHEN T.DateCompleted >= @StartDate AND  T.[Type] = 'OverheadCost' THEN isnull(T.[CostAmt],0) ELSE 0 END) as [OverheadCostInPeriod],
sum(CASE WHEN T.[Type] = 'OverheadCost' THEN  isnull(T.[CostAmt],0) ELSE 0 END) as [OverheadCostToDate],
sum(CASE WHEN T.[Type] = 'GLCost' THEN  isnull(T.[CostAmt],0) ELSE 0 END) as [GLCostToDate],
PMN.PM + CASE WHEN PM2.[PMOtherCount] = 2 THEN ' + 1 other' WHEN PM2.[PMOtherCount] > 2 THEN ' + ' + convert(varchar,PM2.[PMOtherCount]) + ' others' ELSE '' END as [ProjectManager]
FROM @Trans T
LEFT JOIN  (SELECT ProjectID, EntityID, JobDepartmentID,ProjectNum, ProjectName, DateStart,DateEnd FROM Projects ) P
ON T.ProjectID = P.ProjectID
LEFT JOIN (SELECT EntityID, Company, AccountNum FROM Entity) E
ON P.EntityID = E.EntityID
LEFT JOIN ( SELECT Entityid , ProjectID,
sum( CASE WHEN TSDate BETWEEN @StartDate AND @EndDate  THEN  isnull([HrsBilled],0) ELSE 0 END) as [HrsBilledInPeriod] ,
sum( isnull([HrsBilled],0)) as [HrsBilledToDate],
sum( CASE WHEN TSDate BETWEEN @StartDate AND @EndDate  THEN  isnull([EarnedValueHrs],0) ELSE 0 END) as [EarnedValueHrsInPeriod],
sum( CASE WHEN TSDate BETWEEN @StartDate AND @EndDate  THEN  isnull([EarnedValue],0) ELSE 0 END) as [EarnedValueInPeriod],
sum( CASE WHEN TSDate BETWEEN @StartDate AND @EndDate  THEN  isnull([ValueNotBilled],0) ELSE 0 END) as [ValueNotBilledInPeriod],
sum( CASE WHEN TSDate BETWEEN @StartDate AND @EndDate  THEN  isnull(ProjectHrs ,0) ELSE 0 END) as [TotalProjectHrsInPeriod],
sum( isnull(ProjectHrs ,0)) as [TotalProjectHrsToDate],
sum( CASE WHEN TSDate BETWEEN @StartDate AND @EndDate  THEN  isnull(LeaveHrs ,0) ELSE 0 END) as [TotalLeaveHrsInPeriod],
sum( isnull(LeaveHrs  ,0)) as [TotalLeaveHrsToDate],
sum( CASE WHEN TSDate BETWEEN @StartDate AND @EndDate  THEN  isnull(ProjectHrs ,0) * isnull(CTCperHour,0) ELSE 0 END) as [CTCInPeriod],
sum( isnull(ProjectHrs ,0) * isnull(CTCperHour,0)) as [CTCToDate],
sum( CASE WHEN TSDate BETWEEN @StartDate AND @EndDate  THEN  isnull(ProjectHrs ,0) * isnull(HrlOHCost ,0) ELSE 0 END) as [OHCostInPeriod],
sum( isnull(ProjectHrs ,0) * isnull(HrlOHCost ,0)) as [OHCostToDate]
FROM @TSSplitData
WHERE TSDate <= @EndDate
GROUP BY Entityid, ProjectID) TSSD
ON P.Entityid = TSSD.Entityid AND P.ProjectID = TSSD.ProjectID
LEFT JOIN (SELECT min(StaffID) As [PM1StaffID], ProjectID  FROM ProjectManagers GROUP BY ProjectID) PM1
ON P.ProjectID = PM1.ProjectID
LEFT JOIN (SELECT count(StaffID) As [PMOtherCount], ProjectID  FROM ProjectManagers GROUP BY ProjectID) PM2
ON P.ProjectID = PM2.ProjectID
LEFT JOIN (SELECT StaffID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [PM] FROM Staff) PMN
ON PM1.[PM1StaffID] = PMN.StaffID
LEFT JOIN (SELECT * FROM Lookup ) LJD
ON P.JobDepartmentID = LJD.LookupID
CROSS JOIN (SELECT  UserID, StaffID, UserlevelID  FROM Users WHERE UserID = @CurrentUserID ) U
LEFT JOIN (SELECT Distinct ProjectID, StaffID FROM ProjectManagers) PM
ON P.ProjectID = PM.ProjectID AND U.StaffID = PM.Staffid
WHERE P.ProjectID is not null
AND (PM.ProjectID is not null OR U.Userlevelid = 1)
GROUP BY T.ProjectID,isnull(ProjectNum + ' - ','') + P.ProjectName , P.DateStart,P.DateEnd,(isnull(T.SOAmt,0)),
LJD.Value,PMN.PM + CASE WHEN PM2.[PMOtherCount] = 2 THEN ' + 1 other' WHEN PM2.[PMOtherCount] > 2 THEN ' + ' + convert(varchar,PM2.[PMOtherCount]) + ' others' ELSE '' END,
TSSD.TotalProjectHrsInPeriod,TSSD.TotalProjectHrsToDate,TSSD.HrsBilledInPeriod,TSSD.EarnedValueInPeriod,TSSD.EarnedValueHrsInPeriod,TSSD.ValueNotBilledInPeriod,
TSSD.CTCInPeriod,TSSD.CTCToDate, TSSD.HrsBilledToDate, TSSD.[TotalLeaveHrsInPeriod], TSSD.TotalLeaveHrsToDate
) RPT
GROUP BY RPT.ProjectID,RPT.Project, RPT.InceptionDate, RPT.EndDate,RPT.JobDepartment,RPT.ProjectManager
ORDER BY RPT.Project


SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO