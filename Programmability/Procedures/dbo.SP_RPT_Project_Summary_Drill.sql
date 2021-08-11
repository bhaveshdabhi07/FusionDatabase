SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_RPT_Project_Summary_Drill] (@StartDate DateTime, @EndDate DateTime, @ProjectID int)
AS

--Created by	:	Hal Fynn
--Created date	:	2017/05/15 12:24
--Last modified	:	2017/06/28 08:33

/*

DECLARE @StartDate as DateTime
DECLARE @EndDate as DateTime
DECLARE @ProjectID as Int
SET @StartDate = '2017/02/01'
SET @EndDate = '2017/02/28'
SET @ProjectID = 2508
*/
SET NOCOUNT ON
SET ANSI_WARNINGS OFF


--Ensure website-passed date is correct:
SET @EndDate = dateadd(day,1,convert(varchar,@EndDate,111))

--Pre-populate the GL table
EXEC [SP_Acc_GL_Population] @StartDate, @EndDate


--Work out the time split between the different projects during the different months
--(Exlude any Overhead projects since their time would be proportionally split with the other projects anyway)
DECLARE @TSSplitData Table
(
[TSDate] datetime,
[ProjectHrs] float,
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
(CASE WHEN TB.LineStatusID = 5 THEN isnull(TB.TotalHours,0) * isnull(OverrideRate,0)  ELSE 0 END) as [EarnedValue],
(CASE WHEN TB.LineStatusID = 5 THEN isnull(TB.TotalHours,0) ELSE 0 END) as [EarnedValueHrs],
(CASE WHEN isnull(TB.BillingStatusID,0) <> 0 OR isnull(TB.IsComplete,0) <> 1 THEN isnull(TB.TotalHours,0) * isnull(OverrideRate,0)  ELSE 0 END) as [ValueNotBilled],
TB.ProjectID,
U.StaffID,
(CASE WHEN isnull(TB.BillingStatusID,0) = 0 AND isnull(isComplete,0) = 1 THEN isnull(TB.TotalHours,0) ELSE 0 END) as [HoursBilled],
TB.Entityid,
isnull(SCTC.EstHourlyCost  ,S.CosttoCompany ) as [CostToCompanyPerHour],[HrlyOHCost]
FROM TimesheetBilling TB
LEFT JOIN (SELECT ProjectID, JobDepartmentID FROM Projects) P 
ON TB.ProjectID= P.ProjectID
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON TB.UserID = U.USerID
LEFT JOIN (SELECT StaffID, CosttoCompany  FROM Staff) S
ON U.StaffID = S.StaffID 
LEFT JOIN (SELECT StaffID, ValidFrom , ValidTo, EstHourlyCost, AnnualOverheadCosts / CASE WHEN isnull(EstWorkHours,0) <>0 THEN EstWorkHours ELSE 1 END as [HrlyOHCost]  FROM StaffCost ) SCTC
ON S.StaffID = SCTC.StaffID AND TB.TimesheetDate BETWEEN SCTC.ValidFrom AND SCTC.ValidTo 
WHERE TB.TimesheetDate < @Enddate 
AND isnull(P.JobDepartmentID,0) NOT IN (SELECT isnull(JobDepartmentID,0) FROM OverheadJobDepartment)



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
GROUP BY  year(TimesheetDate), month(TimesheetDate), U.StaffID, TS.UserID


DECLARE @Trans TABLE
(
[DateCompleted] datetime,
[GLCategory]  varchar(500),
[RevenueAmt] float,
[RevenueForeignAmt] float,
[CostAmt] float,
[CostForeignAmt] float,
[Currency] varchar(20),
[ROE] Float,
[ProjectID] int,
[JobDepartmentID] int,
[Type] varchar(100),
[StaffID] int
)
INSERT INTO @Trans([DateCompleted],[GLCategory],[RevenueAmt],[RevenueForeignAmt],[CostAmt],[CostForeignAmt],[Currency],[ROE],[ProjectID],[JobDepartmentID],[Type], [StaffID])
SELECT A.* FROM (
		
			--Empty set so table is still populated even if no financial transactions have occured
			SELECT distinct 
			'1900/01/01' as [Date],
			null as [GL],
			0 as [RevenueAmt],
			0 as [RevenueForeignAmt],
			0 as [CostAmt],0 as [CostForeignAmt],
			isnull(P.Currency ,'R') as [Currency],
			1 as [ROE],
			P.ProjectID,
			P.JobDepartmentID,
			null as [Type],
			null as [StaffID]
			FROM Projects P
		
			UNION ALL

			--GL Project Costs (Except Payroll Costs)
			SELECT
			GL.DateCompleted,
			GL,
			0,0,
			isnull(Dr,0) - isnull(Cr,0) as [CostAmt],
			isnull(ForeignDr,0) - isnull(ForeignCr,0) as [CostForeignAmt],
			GL.Currency,
			GL.ROE,
			GL.ProjectID,
			P.JobDepartmentID,
			'OtherCosts',
			null as [staffid]
			FROM AccGL GL
			LEFT JOIN (SELECT ProjectID, JobDepartmentID FROM Projects  ) P
			ON GL.ProjectID = P.ProjectID
			WHERE GL.[Type] in ('EXPENSE', 'COST OF SALES')
			AND GL.Doc Not IN ('Payroll')
			AND GL.ProjectID is not null
			AND GL.DateCompleted < @EndDate

		

			UNION ALL
		
			SELECT 
			SCO.Period  as [Date], 
			'' as [GL],
			0 as [RevenueAmt], 0 as [RevenueForeignAmt],
			((isnull(P.ROE,1) * SCO.OverheadAmtPerPerson ) / SD.TotalHrsForMonth) * [ProjectHrs]  as [HourlyOHCost], 
			((SCO.OverheadAmtPerPerson ) / SD.TotalHrsForMonth) * [ProjectHrs]  as [HourlyOHCostForeignAmt], 
			P.Currency,
			P.ROE,
			P.ProjectID,
			P.JobDepartmentID,
			'OverheadCost',
			SD.StaffID 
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
WHERE 
A.ProjectID = @ProjectID


SELECT TSSD.StaffID, S.[StaffMember],
sum( CASE WHEN TSDate BETWEEN @StartDate AND @EndDate  THEN  isnull(ProjectHrs ,0) ELSE 0 END) as [TotalProjectHrsInPeriod], 
sum( isnull(ProjectHrs ,0)) as [TotalProjectHrsToDate], 
0 as [BonusCostToDate],
sum( isnull(ProjectHrs ,0) * isnull(CTCperHour,0)) + (isnull(T.CostAmt  ,0) ) as [CTCToDate],
(isnull(T.CostAmt  ,0) ) as [OHCostToDate],
0 as [OtherCostsToDate]
FROM @TSSplitData TSSD
LEFT JOIN (SELECT StaffID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [StaffMember] FROM Staff) S
ON TSSD.StaffID = S.StaffID
LEFT JOIN (SELECT  sum( CostAmt) as [CostAmt],  ProjectID, StaffID   FROM @Trans Where Type like 'OverheadCost' AND DateCompleted < @EndDate Group bY ProjectID, StaffID ) T
ON TSSD.ProjectID = T.ProjectID AND TSSD.StaffID = T.StaffID 
WHERE TSDate  < @EndDate 				

AND TSSD.ProjectID = @ProjectID
GROUP BY TSSD.StaffID, S.StaffMember , T.CostAmt 

UNION ALL

SELECT 0 as [StaffID], GLCategory, 0,0,0,0,0, sum(isnull(CostAMT,0))  as [OtherCostsToDate]
FROM @Trans T
WHERE ProjectID = @ProjectID
AND isnull(CostAMT,0) <> 0
AND Type like 'OtherCosts'
GROUP BY GLCategory 

ORDER BY [StaffMember]

SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO