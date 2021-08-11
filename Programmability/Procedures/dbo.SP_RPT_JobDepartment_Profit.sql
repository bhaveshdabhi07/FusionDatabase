SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_RPT_JobDepartment_Profit] (@StartDate DateTime, @EndDate DateTime, @EntityIDArray varchar(8000), @JobDepartmentID  varchar(8000))

as

--Created by	:	Hal Fynn
--Created date	:	2016/10/19 20:38
--Last modified	:	2016/10/19 20:38


/*
DECLARE @StartDate as DateTime
DECLARE @EndDate as DateTime
DECLARE @EntityIDArray as varchar(8000)
DECLARE @JobDepartmentID as varchar(8000)
SET @StartDate = 
SET @EndDate = 
SET @EntityIDArray =	--use '0' for all companies
SET @JobDepartmentID =	--use '0' for all job departments
*/





SET NOCOUNT ON
SET ANSI_WARNINGS OFF

--Pre-populate the GL table
EXEC [SP_Acc_GL_Population] @StartDate, @EndDate


--Work out the time split between the different projects during the different months
--(Exlude any Overhead projects since their time would be proportionally split with the other projects anyway)
DECLARE @TSSplitData Table
	(
	[Year] int,
	[Month] int,
	[ProjectHrs] float,
	[TotalHrs] float,
	[SplitPerc] float,
	[ProjectID] int,
	[StaffID] int
	)
--Only want authorised timesheets.
INSERT INTO @TSSplitData
SELECT 
Year(TB.TimesheetDate) as [Year],
Month(TB.TimesheetDate) as [Month],
Sum(isnull(TB.TotalHours,0)) as [ProjectHours],
(isnull(TBTH.TotalHours,0)) as [TotalHours],
Sum(isnull(TB.TotalHours,0)) / CASE WHEN (isnull(TBTH.TotalHours,0))  = 0 THEN  Sum(isnull(TB.TotalHours,0)) ELSE (isnull(TBTH.TotalHours,0))  END as [SplitPerc],
TB.ProjectID,
U.StaffID
FROM TimesheetBilling TB
LEFT JOIN (SELECT ProjectID, JobDepartmentID FROM Projects) P 
	ON TB.ProjectID= P.ProjectID
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
	ON TB.UserID = U.USerID
LEFT JOIN (	SELECT Year(TBii.TimesheetDate) as [Year], Month(TBii.TimesheetDate) as [Month], Sum(isnull(TotalHours,0)) as [TotalHours], TBii.UserID 
			FROM  TimesheetBilling TBii
			LEFT JOIN (SELECT ProjectID, JobDepartmentID FROM Projects) Pii 
			ON TBii.ProjectID= Pii.ProjectID
			WHERE TBii.TimesheetDate BETWEEN @StartDate AND @EndDate
			AND isnull(Pii.JobDepartmentID,0) NOT IN (SELECT isnull(JobDepartmentID,0) FROM OverheadJobDepartment)
			GROUP BY Year(TBii.TimesheetDate), Month(TBii.TimesheetDate), TBii.UserID  
		   ) TBTH
	ON Year(TB.TimesheetDate) = TBTH.[Year] AND Month(TB.TimesheetDate) = TBTH.[Month] AND TB.UserID = TBTH.UserID
WHERE TB.TimesheetDate BETWEEN @StartDate AND @EndDate
AND isnull(P.JobDepartmentID,0) NOT IN (SELECT isnull(JobDepartmentID,0) FROM OverheadJobDepartment)
GROUP BY Year(TB.TimesheetDate),Month(TB.TimesheetDate),TB.ProjectID,U.StaffID, TBTH.TotalHours


DECLARE @Trans TABLE
	(
	[Year] int,
	[Month] int,
	[RevenueAmt] float,
	[RevenueForeignAmt] float,
	[CostAmt] float,
	[CostForeignAmt] float,
	[Currency] varchar(20),
	[ROE] Float,
	[ProjectID] int,
	[JobDepartmentID] int
	)
INSERT INTO @Trans([Year],[Month],[RevenueAmt],[RevenueForeignAmt],[CostAmt],[CostForeignAmt],[Currency],[ROE],[ProjectID],[JobDepartmentID] )
SELECT A.* FROM (

		--Project Revenue
		SELECT 
		Year(GL.DateCompleted) as [Year],
		Month(GL.DateCompleted) as [Month],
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
		AND GL.ProjectID is not null
		AND GL.DateCompleted BETWEEN @StartDate AND @EndDate

		UNION ALL

		--Project Costs (Except Payroll Costs)
		SELECT
		Year(GL.DateCompleted) as [Year],
		Month(GL.DateCompleted) as [Month],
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
		AND GL.ProjectID is not null
		AND GL.DateCompleted BETWEEN @StartDate AND @EndDate

		UNION ALL
		
		--Non-project-specific payroll items
		SELECT  
		Year(P.DatePaid) as [Year],
		Month(P.DatePaid) as [Month],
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
		AND P.DatePaid BETWEEN @StartDate AND @EndDate

		UNION ALL


		--Project-specific payroll items
		SELECT  
		Year(P.DatePaid) as [Year],
		Month(P.DatePaid) as [Month],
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
		AND P.DatePaid BETWEEN @StartDate AND @EndDate
) A
LEFT JOIN (SELECT ProjectID, EntityID FROM Projects) P
ON isnull(A.ProjectID,0) = isnull(P.ProjectID ,0)
WHERE 
(@EntityIDArray = '0' OR  CharIndex( ',' + convert(varchar,P.EntityID) +',' ,  ',' + @EntityIDArray + ',') > 0)
AND 
(@JobDepartmentID = '0' OR  CharIndex( ',' + convert(varchar,A.JobDepartmentID) +',' ,  ',' + @JobDepartmentID + ',') > 0)

DECLARE @Rpt TABLE
	(
	[JobDepartmentID] int, 
	[Date] datetime,
	[BillingMTD] money,
	[CostMTD] money,
	[ProfitMTD] money,
	[BillingYTD] money,
	[CostYTD] money,
	[ProfitYTD] money
	)

INSERT INTO @Rpt
SELECT  
JobDepartmentID,
cast(convert(varchar,T.[Year]) + '/' + convert(varchar,T.[Month]) + '/01' as DateTime) as [Date] ,
Cast(SUM(isnull(T.RevenueAmt,0)) as money) as  [BillingPerMonth],
Cast(SUM(isnull(T.CostAmt,0)) as money) as [CostPerMonth],
Cast((CASE WHEN  sum(isnull(T.CostAmt,0)) = 0  THEN 2 ELSE sum(isnull(T.RevenueAmt,0)) / sum(isnull(T.CostAmt,0)) END - 1) * 100 as money) as [MTDProfit] ,
0,0,0
FROM @Trans T
GROUP BY T.[Year], T.[Month],JobDepartmentID


SELECT 
R.JobDepartmentID,
LBU.Value as [JobDepartment],
R.[Date],
R.[BillingMTD] ,R.[CostMTD],R.[ProfitMTD],
SUM(Rii.[BillingMTD]) as [BillingYTD],
Sum(Rii.[CostMTD]) as [CostYTD],
Cast((CASE WHEN  sum(isnull(Rii.CostMTD,0)) = 0  THEN 2 ELSE sum(isnull(Rii.BillingMTD,0)) / sum(isnull(Rii.CostMTD,0)) END - 1) * 100 as money) as [YTDProfit] 
FROM @Rpt R 
LEFT JOIN @Rpt Rii
ON isnull(R.JobDepartmentID,0) = isnull(Rii.JobDepartmentID,0) AND  Rii.[Date] <= R.[Date] 
LEFT JOIN Lookup LBU 
ON  R.JobDepartmentID = LBU.LookupID
GROUP BY LBU.Value,R.[BillingMTD] ,R.[CostMTD],R.[ProfitMTD], R.[Date], R.JobDepartmentID
ORDER BY LBU.Value, R.[Date]

SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO