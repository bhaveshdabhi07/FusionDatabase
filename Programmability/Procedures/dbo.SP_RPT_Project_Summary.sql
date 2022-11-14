SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_RPT_Project_Summary] (
@Start AS INT,
@Length AS INT,
@SortColumn AS INT,
@SortDir AS NVARCHAR(10),
@StartDate DateTime, 
@EndDate DateTime,
@EntityIDArray varchar(8000), 
@JobDepartmentID varchar(8000), 
@ProjectStateID int, 
@CurrentUserID int, 
@GroupByHolding bit)
AS

--Created by		:	Hal Fynn
--Created date		:	2016/11/07 08:41
--Last modified by	:	Hal Fynn
--Last modified		:	2018/10/19 16:56

/*

DECLARE @StartDate as DateTime
DECLARE @EndDate as DateTime
DECLARE @EntityIDArray as varchar(8000)
DECLARE @JobDepartmentID as varchar(8000)
DECLARE @ProjectStateID as int 
DECLARE @CurrentUserID as int
DECLARE @GroupByHolding as bit
SET @StartDate = '2016/02/01'
SET @EndDate = '2017/02/28'
SET @EntityIDArray = '0'	--use '0' for all companies
SET @JobDepartmentID =	0 --use '0' for all job departments
SET @ProjectStateID = 0
SET @CurrentUserID =1
SET @GroupByHolding = 1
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
[EarnedValue] float,
[ProjectID] int,
[StaffID] int,
[HrsBilled] float,
[Entityid] int,
[CTCPerHour] float
)
--Only want authorised timesheets.
INSERT INTO @TSSplitData
SELECT 
convert(varchar,TB.TimesheetDate,111),
(isnull(TB.TotalHours,0)) as [ProjectHours],
(CASE WHEN TB.LineStatusID = 5 THEN isnull(TB.TotalHours,0) * isnull(OverrideRate,0)  ELSE 0 END) as [EarnedValue],
TB.ProjectID,
U.StaffID,
(CASE WHEN isnull(TB.BillingStatusID,0) = 0 AND isnull(isComplete,0) = 1 THEN isnull(TB.TotalHours,0) ELSE 0 END) as [HoursBilled],
TB.Entityid,
isnull(SCTC.EstHourlyCost  ,S.CosttoCompany ) as [CostToCompanyPerHour]
FROM TimesheetBilling TB
LEFT JOIN (SELECT ProjectID, EntityID, JobDepartmentID FROM Projects) P 
ON TB.ProjectID= P.ProjectID
Left Join (Select EntityID, AlternateCompanyID From Entity) EH
	ON P.EntityID = EH.EntityID
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON TB.UserID = U.USerID
LEFT JOIN (SELECT StaffID, CosttoCompany  FROM Staff) S
ON U.StaffID = S.StaffID 
LEFT JOIN (SELECT StaffID, ValidFrom , ValidTo, EstHourlyCost FROM StaffCost ) SCTC
ON S.StaffID = SCTC.StaffID AND TB.TimesheetDate BETWEEN SCTC.ValidFrom AND SCTC.ValidTo 
WHERE TB.TimesheetDate <= @EndDate
AND isnull(P.JobDepartmentID,0) NOT IN (SELECT isnull(JobDepartmentID,0) FROM OverheadJobDepartment)
AND isnull(TB.TotalHours,0) <> 0
AND (@EntityIDArray = '0' OR  CharIndex( ',' + convert(varchar,P.EntityID) +',' ,  ',' + @EntityIDArray + ',') > 0   OR  CharIndex( ',' + convert(varchar,EH.AlternateCompanyID) +',' ,  ',' + @EntityIDArray + ',') > 0)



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
LEFT JOIN (SELECT ProjectID, EntityID, JobDepartMentID FROM Projects)P
	ON TS.ProjectID = P.ProjectID
Left Join (Select EntityId, AlternateCompanyID From Entity) EH
	ON P.EntityID = EH.EntityID
LEFT JOIN (SELECT JobDepartmentID  FROM OverheadJobDepartment) OJD
	ON P.JobDepartmentID = OJD.JobDepartmentID 
LEFT JOIN (SELECT UserID ,StaffID FROM USers ) U 
	ON TS.UserID = U.UserID 
WHERE TimesheetDate < DateAdd(Month,1,@EndDate)
	AND OJD.JobDepartmentID is null
	ANd (@EntityIDArray = '0' OR  CharIndex( ',' + convert(varchar,P.EntityID) +',' ,  ',' + @EntityIDArray + ',') > 0   OR  CharIndex( ',' + convert(varchar,EH.AlternateCompanyID) +',' ,  ',' + @EntityIDArray + ',') > 0)
GROUP BY  year(TimesheetDate), month(TimesheetDate), U.StaffID, TS.UserID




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
[SOAmt] float
)
INSERT INTO @Trans([DateCompleted],[RevenueAmt],[RevenueForeignAmt],[CostAmt],[CostForeignAmt],[Currency],[ROE],[ProjectID],[JobDepartmentID],[SOAmt] )
SELECT A.*, CASE WHEN isnull(SO.[SOExVAT],0)  > 0 THEN  isnull(SO.[SOExVAT],0) ELSE CE.[CEExVAT]  END  as [ContractVal] FROM (

		--GL Project Revenue
		SELECT 
		GL.DateCompleted,
		isnull(Cr,0) - isnull(Dr,0) as [RevenueAmt],
		isnull(ForeignCr,0) - isnull(ForeignDr,0) as [RevenueForeignAmt],
		0 as [CostAmt],0 as [CostForeignAmt],
		GL.Currency,
		GL.ROE,
		GL.ProjectID,
		P.JobDepartmentID
		FROM AccGL GL
		LEFT JOIN (SELECT ProjectID, JobDepartmentID FROM Projects  ) P
		ON GL.ProjectID = P.ProjectID
		WHERE GL.[Type] in ('INCOME', 'OTHER INCOME')
		AND GL.Doc Not IN ('Payroll')
		AND isnull(GL.ProjectID,0) <> 0
		AND GL.DateCompleted <= @EndDate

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
		P.JobDepartmentID
		FROM AccGL GL
		LEFT JOIN (SELECT ProjectID, JobDepartmentID FROM Projects  ) P
		ON GL.ProjectID = P.ProjectID
		WHERE GL.[Type] in ('EXPENSE', 'COST OF SALES')
		AND GL.Doc Not IN ('Payroll')
		AND isnull(GL.ProjectID,0) <> 0
		AND GL.DateCompleted <= @EndDate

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
		P.JobDepartmentID
		FROM Projects P
		
		/*UNION ALL

		--Non-project-specific payroll items
		SELECT  
		P.DatePaid,
		0,0,
		PE.Amount * isnull(P.ROE,1) * isnull(SD.SplitPerc,1) as [CostAmt],
		PE.Amount * isnull(SD.SplitPerc,1)   as [CostForeignAmt],
		P.Currency,
		P.ROE,
		SD.ProjectID,
		Proj.JobDepartmentID
		FROM AccPayroll P
		LEFT JOIN ( 
		SELECT DocID, StockID, Amount FROM AccPayrollEarnings WHERE isnull(ProjectID,0) = 0
		UNION ALL
		SELECT DocID, StockID, Amount FROM AccPayrollDeductions WHERE isnull(ProjectID,0) = 0
		) PE
		ON P.DocID = PE.DocID
		LEFT JOIN @TSSplitData SD
		ON Year(P.DatePaid) = SD.[Year] AND Month(P.DatePaid) = SD.[Month] AND P.StaffID = SD.StaffID 
		LEFT JOIN (SELECT ProjectID, JobDepartmentID From Projects) Proj
		ON SD.ProjectID = Proj.ProjectID 
		WHERE P.DocStatus = 'Completed'
		AND P.DatePaid <= @EndDate
		
		
		UNION ALL

		--Project-specific payroll items
		SELECT  
		P.DatePaid,
		0,0,
		PE.Amount * isnull(P.ROE,1)  as [CostAmt],
		PE.Amount  as [CostForeignAmt],
		P.Currency,
		P.ROE,
		PE.ProjectID,
		Proj.JobDepartmentID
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
		AND P.DatePaid <= @EndDate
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
		P.JobDepartmentID
		FROM StaffCostOverhead SCO
		LEFT JOIN (SELECT * FROM @Split )  SD 
			ON Month(SCO.Period) = SD.[TSMonth] AND  Year(SCO.Period) = SD.[TSYear]
		LEFT JOIN  (SELECT StaffID,ProjectID, Sum(ProjectHrs ) as [ProjectHrs], Month(TSDate) as [TSMonth], Year(TSDate) as [TSYear]  FROM @TSSplitData Group BY staffid,ProjectID, Month(TSDate), year(TSDate)) TS
			ON SD.StaffID = TS.StaffID  AND SD.TSMonth = TS.TSMonth AND SD.TSYear = TS.TSYear 
		LEFT JOIN (SELECT ProjectID, JobDepartmentID, Currency,ROE FROM Projects) P
			ON TS.ProjectID = P.ProjectID
		WHERE SCO.Period  < dateadd(month,1,@EndDate)
		AND isnull(P.ProjectID,0) <> 0
		
) A
LEFT JOIN (SELECT ProjectID, EntityID,ProjectStateID FROM Projects) P
ON isnull(A.ProjectID,0) = isnull(P.ProjectID ,0)
LEFT JOIN (SELECT EntityID, AlternateCompanyID  FROM Entity ) EH
ON P.EntityID = EH.EntityID 
LEFT JOIN (	SELECT DM.Entityid, Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (1+ isnull(HandlingFeePerc,0) /100 )) as [SOExVAT]
			FROM DEBTOR_DETAIL DD
			LEFT JOIN (SELECT DocID , DocStatus,DocType, ProjectID, Entityid FROM DEBTOR_MASTER WHERE  DateCompleted <= @EndDate) DM
			ON DD.DocID = DM.DocID 
			WHERE isnull(ComponentOfLineID,0) = 0 
			AND DM.DocType = 'Sales Order'
			AND DM.DocStatus in ('Completed', 'Accepted')
			Group by DM.Entityid) SO
	ON isnull(P.Entityid,0) = isnull(SO.Entityid ,0)
LEFT JOIN (	SELECT DM.Entityid, Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (1+ isnull(HandlingFeePerc,0) /100 )) as [CEExVAT]
			FROM COST_ESTIMATE_DETAIL DD
			LEFT JOIN (SELECT DocID , DocStatus, ProjectID, Entityid FROM COST_ESTIMATE_MASTER /*WHERE  DateCompleted <= @EndDate*/ ) DM
			ON DD.DocID = DM.DocID 
			LEFT JOIN (SELECT distinct ProjectID, DocID FROM ProjectBudgetQuotes ) PQ
			ON DD.DocID = PQ.DocID AND isnull(DD.ProjectID, DM.ProjectID) = PQ.ProjectID 
			WHERE isnull(ComponentOfLineID,0) = 0 
			AND DM.DocStatus in ('Completed', 'Accepted')
			AND PQ.DocID is null 
			Group by DM.Entityid) CE
	ON isnull(P.Entityid,0) = isnull(CE.Entityid ,0)
WHERE 
(@EntityIDArray = '0' OR  CharIndex( ',' + convert(varchar,P.EntityID) +',' ,  ',' + @EntityIDArray + ',') > 0   OR  CharIndex( ',' + convert(varchar,EH.AlternateCompanyID) +',' ,  ',' + @EntityIDArray + ',') > 0)
AND 
(@JobDepartmentID = '0' OR  CharIndex( ',' + convert(varchar,A.JobDepartmentID) +',' ,  ',' + @JobDepartmentID + ',') > 0)
AND 
(isnull(P.ProjectStateID,0) = isnull(@ProjectStateID,0) OR isnull(@ProjectStateID,0) = 0 )


--Push into temp table so that totals can be summed (which should NOT be happening in this stored procedure, Bhavesh! Don't ever change these reports again!)

SELECT 
RPT.EntityID,
RPT.Client,
Cast(sum(isnull(RPT.[ContractValue],0)) as money) as [ContractValue],
Cast(sum(isnull(RPT.BilledInPeriod,0)) as money) as [BilledInPeriod],
Cast(sum(isnull(RPT.ProjectBilledToDate,0)) as money) as [ProjectBilledToDate],
Cast(sum(isnull(RPT.HrsSpent,0)) as money) as [HrsSpent],
Cast(sum(isnull(RPT.HrsBilled,0)) as money) as [HrsBilled],
Cast(sum(isnull(RPT.EarnedValue,0)) as money) as [EarnedValue],
Cast(sum(isnull(RPT.CostInPeriod,0)) as money) as [CostInPeriod],
Cast(sum(isnull(RPT.ProjectCostToDate,0)) as money) as [ProjectCostToDate], 
Cast(sum(isnull(RPT.BilledInPeriod,0)) - sum(isnull(RPT.CostInPeriod,0)) as money) as [ProfitInPeriod],
Cast(sum(isnull(RPT.ProjectBilledToDate,0)) - sum(isnull(RPT.ProjectCostToDate,0)) as money) as [ProfitToDate],
--CASE WHEN sum(isnull( RPT.CostInPeriod,0)) <> 0 THEN  (sum(isnull(RPT.BilledInPeriod,0)) - sum(isnull(RPT.CostInPeriod,0)))  / sum(isnull( RPT.CostInPeriod,0)) ELSE 0 END * 100 as  [OpperatingMargin]
CASE WHEN sum(isnull( RPT.BilledInPeriod,0)) <> 0 THEN  (sum(isnull(RPT.BilledInPeriod,0)) - sum(isnull(RPT.CostInPeriod,0)))  / sum(isnull( RPT.BilledInPeriod,0)) ELSE 0 END * 100 as  [OpperatingMargin]
INTO #RPT
FROM (
			SELECT 
			isnull(EH.EntityID,E.EntityID) as [EntityID],
			isnull(EH.HoldingCompany, E.Company) as [Client],
			(isnull(T.SOAmt,0)) as [ContractValue],
			sum(CASE WHEN T.DateCompleted >= @StartDate THEN isnull(T.[RevenueAmt],0) ELSE 0 END) as [BilledInPeriod],
			sum(isnull(T.[RevenueAmt],0)) as [ProjectBilledToDate],
			(isnull(TSSD.ProjectHrs,0)) as [HrsSpent],
			(isnull(TSSD.HrsBilled,0)) as [HrsBilled],
			(isnull(TSSD.[EarnedValue],0)) as [EarnedValue],
			sum(CASE WHEN T.DateCompleted BETWEEN @StartDate AND @EndDate THEN isnull(T.[CostAmt],0) ELSE 0 END) + isnull(TSSD.PeriodCTC ,0)  as [CostInPeriod],
			sum(isnull(T.[CostAmt],0)) + isnull(TSSD.TotalCTC ,0)   as [ProjectCostToDate]
			FROM @Trans T
			LEFT JOIN  (SELECT  ProjectID, EntityID, JobDepartmentID FROM Projects ) P
			ON T.ProjectID = P.ProjectID 
			LEFT JOIN (SELECT  EntityID, Company, AccountNum, AlternateCompanyID  FROM Entity) E
			ON P.EntityID = E.EntityID
			LEFT JOIN (SELECT  EntityID, isnull(Company,'') as [HoldingCompany], isnull(AccountNum,'') as [HoldingAccountNum] FROM Entity) EH
			ON EH.EntityID = E.AlternateCompanyID  AND @GroupByHolding = 1
			LEFT JOIN (	SELECT  Entityid ,
						sum( CASE WHEN TSDate BETWEEN @StartDate AND @EndDate  THEN  isnull([HrsBilled],0) ELSE 0 END) as [HrsBilled] ,
						sum( CASE WHEN TSDate BETWEEN @StartDate AND @EndDate  THEN  isnull([EarnedValue],0) ELSE 0 END) as [EarnedValue], 
						sum( CASE WHEN TSDate BETWEEN @StartDate AND @EndDate  THEN  isnull(ProjectHrs ,0) ELSE 0 END) as [ProjectHrs], 
						sum( CASE WHEN TSDate BETWEEN @StartDate AND @EndDate  THEN  isnull(ProjectHrs ,0) * isnull(CTCperHour,0) ELSE 0 END) as [PeriodCTC],
						sum( CASE WHEN TSDate <= @EndDate  THEN  isnull(ProjectHrs ,0) * isnull(CTCperHour,0) ELSE 0 END) as [TotalCTC]
						FROM @TSSplitData 
						WHERE TSDate <  @EndDate 				
						GROUP BY Entityid) TSSD
			ON P.Entityid = TSSD.Entityid
			CROSS JOIN (SELECT  UserID, StaffID, UserlevelID  FROM Users WHERE UserID = @CurrentUserID ) U
			LEFT JOIN (SELECT Distinct ProjectID, StaffID FROM ProjectManagers) PM
			ON P.ProjectID = PM.ProjectID AND U.StaffID = PM.Staffid
			WHERE isnull(P.ProjectID,0) <> 0
			AND (PM.ProjectID is not null OR U.Userlevelid = 1)
			GROUP BY isnull(EH.EntityID,E.EntityID),isnull(EH.HoldingCompany, E.Company) ,isnull(TSSD.HrsBilled ,0), TSSD.[EarnedValue],isnull(TSSD.ProjectHrs ,0),TSSD.[TotalCTC],TSSD.[PeriodCTC], (isnull(T.SOAmt,0))
) RPT
WHERE RPT.EntityID is not null
GROUP BY RPT.EntityID,RPT.Client --, HrsBilled, HrsSpent ,isnull(RPT.[ContractValue],0)
ORDER BY RPT.Client

--Fianl Report:
SELECT 
RPTTotals.*,
RPT.*
FROM #RPT RPT
CROSS JOIN (SELECT Count(EntityID)  as [ROW_COUNT],
			SUM(ContractValue) as [TotalContractValueSum],
			SUM(BilledInPeriod)  as [TotalBilledPeriodSum],
			SUM(HrsSpent) as [TotalHrsSum],
			SUM(HrsBilled) as [TotalHrsBilledSum],
			SUM(CostInPeriod) as [TotalCostsSum],
			AVG(OpperatingMargin)  as [TotalOpMarginAvg],
			0 as [RowNumber]
			FROM #RPT) RPTTotals 

DROP TABLE #RPT



					
						
SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO