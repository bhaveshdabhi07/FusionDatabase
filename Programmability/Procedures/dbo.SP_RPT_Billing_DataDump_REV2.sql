SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_RPT_Billing_DataDump_REV2]

@UserID nvarchar(4000),
@EntityID nvarchar(4000),
@ProjectID int = null,
@ModuleID int = null,
@BusinessUnitID nvarchar(4000),
@StartDate datetime,
@EndDate datetime,
@GroupBy nvarchar(50),
@UsePayrollCost bit = 0

As


--Created by		:	Hal Fynn
--Created date		:	2018/12/04 13:09
--Last modified	by	:	Hal Fynn
--Last modified		:	2019/08/27 13:19


/*
DECLARE @UserID as nvarchar(4000)
DECLARE @EntityID as nvarchar(4000)
DECLARE @ProjectID as int 
DECLARE @ModuleID as int
DECLARE @BusinessUnitID  as nvarchar(4000)
DECLARE @StartDate as datetime
DECLARE @EndDate as datetime
DECLARE @GroupBy as  nvarchar(50)
DECLARE @UsePayrollCost as bit = 1

SET @UserID = '0'
SET @Entityid = '0'
SET @ProjectID = 6022
SET @ModuleID = 0
SET @BusinessUnitID = '0'
SET @Startdate = '2019/04/01'
SET @EndDate = '2019/04/30'
SET @GroupBy = 'Client'
 */

--CV_BillingReport_BU


SET ANSI_WARNINGS OFF
SET  ARITHABORT ON
SET NOCOUNT ON


--DECLARE @GroupBy as varchar(50) --Client, Project, Business Unit, User Name, Business Unit and Client
--SET @GroupBy = '{groupby}'


--Temp Table for collecting timesheet data, cost rates, and project rates
IF OBJECT_ID('tempdb..#TempData') IS NOT NULL
BEGIN
	DROP TABLE #TempData
END
CREATE TABLE #TempData 
(
[DuplicateCount] int,
[TSDate] datetime,
[Acc No] varchar(50),
[Company] varchar(1000),
[Project No] varchar(50),
[Project] varchar(500),
[Module] varchar(500),
[Staff No] varchar(50),
[Staff] varchar(1000),
[Hours] decimal(18,2),
[Rate] decimal(18,2),
[RateStartDate] date,
[RateEndDate] date,
[CalculatedRatePerHour] float,
[CostPerHour] decimal(18,2),
[CalculatedCostPerHour] float,
[CalculatedCostPerHourPayroll] float,
[CostPerMonth] decimal(18,2),
[CostPerMonthPayroll] decimal(18,2),
[BusinessUnit] varchar(1000),
[BillableHours] decimal(18,2),
[NonBillableHours] decimal(18,2),
[TimeOffHours] decimal(18,2),
[NoCostHours] decimal(18,2),
[BillingTypeID] int,
[BillingStatusID] int,
[StaffBusinessUnit] varchar(1000),
[EntityID] int,
[ProjectID] int,
[UserID] int,
[IsPermanent] bit
)

--Populate Temp Table
INSERT INTO #TempData
SELECT 
count(DA.Timesheetid),
DA.Date,
isnull(E.AccountNum, E.EntityID), 
isnull(E.Company,''),
isnull(P.ProjectNum,convert(varchar,P.ProjectID)),
isnull(P.ProjectName,''),
isnull(M.ModuleName,''),
isnull(S.StaffNum,S.StaffID),
S.Staff,
sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) as [Hours],
sum(CASE WHEN  (RCA.ConsultantID) is not null THEN (RCA.[RateAmount]) 
	ELSE CASE WHEN PBT.[BillingTypeID]= 2 THEN [FixedProjectRate] 
	ELSE CASE WHEN isnull(RCR.IsFixedMonthlyRate,0) =1 THEN RCR.[RateAmount] 
	ELSE CASE WHEN isnull(RCR.IsFixedMonthlyRate,0) =0 THEN RCR.[RateAmount] 
	END END END END )  as [BillingRate],
isnull(RCR.ValidFrom, isnull(PFB.DateFrom, RCA.ValidFrom)) as [RateStartDate],
isnull(RCR.ValidTo, isnull(PFB.DateTo, RCA.ValidTo)) as [RateEndDate],
null as [CalculatedRatePerHour],
ISNULL(RCC.[RateAmount],isnull(CTC.EstHourlyCost * isnull(CTCER.Rate,1),S.CostToCompany)) as [CostPerHour],
null as [CalculatedCostPerHour],
null as [CalculatedCostPerHourPayroll],
CASE WHEN isnull(IsHourlyContractor,0) = 0 THEN CTC.EstMonthlyCost ELSE null  END as [CostPerMonth],
CASE WHEN @UsePayrollCost = 1 THEN isnull(APE.[PurePayroll],0) ELSE 0 END as [CostPerMonthPayroll],
ISNULL(LBusUnit.Value, '') AS [BusinessUnit],
CASE WHEN BillingStatusID = 0  AND isnull(WT.Value,'') not like '%No Cost%' AND isnull(WT.Value,'') not like '%Leave%' AND isnull(WT.Value,'') NOT like '%Holiday%' THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [BillableHours],
CASE WHEN BillingStatusID <> 0  AND isnull(WT.Value,'') not like '%Leave%' AND isnull(WT.Value,'') NOT like '%Holiday%' THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [NonBillableHours],
CASE WHEN isnull(WT.Value,'') like '%Leave%' OR isnull(WT.Value,'') like '%Holiday%'  THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [TimeOffHours],
CASE WHEN BillingStatusID = 4 THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0.0 END as [NoCostHours],
max(CASE WHEN isnull(RCR.IsCostPlusValue,0) =1 THEN 9 ELSE CASE WHEN isnull(RCR.IsCostPlusMarkup,0) = 1 THEN 8 ELSE CASE WHEN [BillingTypeID] = 7 THEN 7 ELSE CASE WHEN  (RCA.ConsultantID) is not null THEN 6 ELSE CASE WHEN [BillingTypeID]= 2 THEN 2 ELSE CASE WHEN isnull(RCR.IsFixedMonthlyRate,0) =1 THEN 1 ELSE CASE WHEN isnull(RCR.IsFixedMonthlyRate,0) =0 THEN  0 END END END END END END END) as [BillingTypeID],
-- 0=hourly rate per user, 1=fixed rate per user (regardless of hours), 2=fixed rate per project, 3=Milestone based, 4=Adhoc, 5=SLA, 6=Fixed Client Rate, 7=Internal, 8=CTC + Markup%, 9=CTC + Value
DA.BillingStatusID,
LSBusUnit.Value as [StaffBusinessUnit],
P.EntityID, 
P.[ProjectID], 
DA.[ForUserID], 
S.isPermanent
FROM
	(	
		--Timesheets not yet authorised
		SELECT  TimesheetID, ForUserID, ProjectID, ModuleID,DevApptStatus,[Date],EndDate,EntityID,Notes,[Subject],DA.GeneralDescription, null as [OverrideRate], 
		isnull(T.NeedInvoice,0) as [BillingStatusID], 
		1 as [LineStatusID]
		FROM DevAppointment DA
		LEFT JOIN (SELECT TimesheetID, DevApptID, NeedInvoice FROM Timesheet) T
			ON DA.DevApptID = T.DevApptID
		WHERE isnull(T.TimesheetID,0) NOT in (SELECT TimesheetID FROM TimesheetBilling)
		
		UNION ALL
		--Timesheets already authorised
		SELECT TimesheetID, UserID, ProjectID, ModuleID, null as [DevapptStatus], Timesheetdate, dateadd(n,TotalHours * 60.00 ,Timesheetdate),EntityID, Notes, [Subject], ClientRef , overriderate,isnull(BillingStatusID,0),isnull(LineStatusID,1)
		FROM TimesheetBilling
	) DA
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
	ON DA.ForUserID = U.UserID
LEFT JOIN (SELECT StaffID, CASE WHEN isnull(Nickname,'') = '' THEN Firstname ELSE NickName END + ' ' + isnull(surname,'') as [Staff], StaffNum, JobDepartment, CASE WHEN isContractor = 1 OR isOther = 1 THEN 0 ELSE 1 END as [IsPermanent], DoNotShowOnBillingReport, CostToCompany  FROM Staff) S
	ON U.StaffID = S.StaffID 
LEFT JOIN (SELECT * FROM StaffCost) CTC
	ON S.StaffID = CTC.StaffID AND DA.[Date] between CTC.ValidFrom AND CTC.ValidTo
LEFT JOIN (SELECT * FROM ExchangeRates) CTCER
	ON CTC.ExchangeRateID = CTCER.ExchangeRateID 
LEFT JOIN (SELECT SL.StaffID,  isnull(SL.ChangedToDeptID ,SL.CurrentDeptID) as [CurrentDeptID], SL.EffectiveDate as [FromDate], isnull(min(SLi.EffectiveDate),'9999/12/31' )  as [ToDate]
			FROM Staff_Log SL
			LEFT JOIN (SELECT * FROM Staff_Log) SLi
			ON SL.StaffID = SLi.StaffID AND Sli.EffectiveDate > SL.EffectiveDate
			GROUP BY SL.StaffID,  isnull(SL.ChangedToDeptID ,SL.CurrentDeptID), SL.EffectiveDate
			UNION ALL
			SELECT StaffID, ChangedFromDeptID , '1900/01/01' , EffectiveDate  FROM Staff_Log
			WHERE ID in (SELECT Min(ID) FROM Staff_Log GROUP BY StaffID )
			)	SL
	ON S.StaffID= SL.StaffID AND DA.[Date] BETWEEN SL.FromDate AND SL.ToDate
LEFT JOIN (SELECT ProjectID,  ProjectNum, ProjectName, EntityID,DivID, projectTypeID, JobDepartmentID, isnull(FixedClientRate,0) as[FixedClientRate] FROM Projects) P
	ON DA.ProjectID = P.ProjectID
LEFT JOIN (SELECT  ProjectId,  isnull(Amount,0) as [FixedProjectRate], DateFrom, DateTo FROM ProjectFixedBilling) PFB
	ON DA.ProjectID = PFB.ProjectID AND DA.[Date] Between  convert(varchar,PFB.DateFrom,111) + ' 00:00:00' AND  convert(varchar,PFB.DateTo,111) + ' 23:59:59'
LEFT JOIN (SELECT ProjectID, Min(StaffID) as [StaffID] FROM ProjectManagers Group by ProjectID) PM
	ON P.ProjectID = PM.ProjectID
LEFT JOIN (SELECT ModuleID, ModuleName,TimesheetReportCatID,[Status] FROM Modules) M
	ON DA.ModuleID = M.ModuleID
LEFT JOIN (SELECT * FROM Lookup) WT
	ON M.TimesheetReportCatID = WT.Lookupid
LEFT JOIN (SELECT EntityID, Company, AccountNum FROM Entity) E
	ON DA.EntityID = E.EntityID
LEFT JOIN (SELECT LookupID, Value FROM Lookup) LS
	ON DA.DevApptStatus = LS.LookupID
LEFT JOIN (SELECT ProjectID, ModuleID, ConsultantID, RateAmount as [RateAmount], IsFixedMonthlyRate, IsCostPlusMarkup, IsCostPlusValue, ValidFrom, ValidTo FROM RateCardAmount WHERE isnull(IsCostToCompany,0) = 0 AND isnull(RateAmount,0) > 0 ) RCR
	ON (DA.ProjectID = RCR.ProjectID ) AND DA.ModuleID = RCR.ModuleID AND S.StaffID = RCR.ConsultantID AND DA.[Date] BETWEEN  RCR.ValidFrom AND RCR.ValidTo
LEFT JOIN (SELECT ProjectID, ModuleID, ConsultantID, RateAmount as [RateAmount], ValidFrom, ValidTo FROM RateCardAmount WHERE isnull(IsCostToCompany,0) = 1 ) RCC
	ON (DA.ProjectID = RCC.ProjectID OR RCC.ProjectID = 0 ) AND (DA.ModuleID = RCC.ModuleID  OR RCC.ModuleID =0) AND S.StaffID = RCC.ConsultantID AND DA.[Date] BETWEEN  RCC.ValidFrom AND RCC.ValidTo
LEFT JOIN Lookup LBusUnit 
	ON LBusUnit.LookupID = P.JobDepartmentID
LEFT JOIN Lookup LSBusUnit 
	ON LSBusUnit.LookupID = isnull(SL.CurrentDeptID, S.JobDepartment)
LEFT JOIN (SELECT ProjectID, max(BillingTypeID) as [BillingTypeID] FROM ProjectBilling WHERE BillingTypeID <> 6 GROUP BY ProjectID) PBT
	ON P.ProjectID = PBT.ProjectID
LEFT JOIN (SELECT distinct ConsultantID, ProjectID, ValidFrom, ValidTo,RateAmount FROM RateCardAmount WHERE IsFixedClientRate = 1  AND isnull(RateAmount,0) <> 0 ) RCA
	ON S.StaffID = RCA.ConsultantID AND P.ProjectID = RCA.ProjectID AND DA.Date Between RCA.ValidFrom AND RCA.ValidTo
LEFT JOIN (SELECT distinct DocID, StaffID, DatePaid FROM AccPayroll ) AP
	ON S.StaffID = AP.StaffID AND year(DA.[Date] ) = year(AP.DatePaid) AND month( DA.[Date] ) = Month(AP.DatePAid)
LEFT JOIN (SELECT docid, sum(isnull(Amount,0)) as [PurePayroll]  FROM AccPayrollEarnings WHERE isnull(IsBenefit,0) = 0 GROUP BY docid ) APE
	ON AP.DocID = APE.DocID 
--{where}
WHERE (@UserID = '0' OR  CharIndex( ',' + convert(varchar,DA.ForUserId) +',' ,  ',' + @UserID + ',') > 0)
AND (@EntityID = '0' OR  CharIndex( ',' + convert(varchar,DA.EntityID) +',' ,  ',' + @EntityID + ',') > 0)
AND (@BusinessUnitID = '0' OR  CharIndex( ',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnitID + ',') > 0)
AND (DA.ProjectID = @ProjectID OR 0= @ProjectID)
AND (DA.ModuleID = @ModuleID OR 0= @ModuleID)
AND DA.Date between @StartDate and dateadd(day,1,@EndDate)

GROUP BY Da.TimesheetID, isnull(E.AccountNum, E.EntityID), isnull(E.Company,''),isnull(P.ProjectNum,convert(varchar,P.ProjectID)),isnull(P.ProjectName,''),
isnull(S.StaffNum,S.StaffID),S.Staff,DA.OverrideRate,  M.ModuleName, LBusUnit.Value,LineStatusID,RCC.[RateAmount],CTCER.Rate,CTC.EstHourlyCost, 
S.CostToCompany,DA.BillingStatusID, WT.Value, LSBusUnit.Value,P.EntityID,P.ProjectID,DA.ForUserID,CTC.IsHourlyContractor,CTC.EstMonthlyCost,DA.Date, S.IsPermanent,
CASE WHEN @UsePayrollCost = 1 THEN isnull(APE.[PurePayroll],0) ELSE 0 END,
isnull(RCR.ValidFrom, isnull(PFB.DateFrom, RCA.ValidFrom)),
isnull(RCR.ValidTo, isnull(PFB.DateTo, RCA.ValidTo))


--Temp table for storing total hours per user per client per project per month
DECLARE @Totals as TABLE 
(
TSYear int,
TSMonth int,
UserID bigint, 
EntityID bigint,
ProjectID bigint,
[TotalBillableHrsInMonth] float,
[TotalCostHrsInMonth] float
)
INSERT INTO @Totals
SELECT Year(DA.[Date]), Month(DA.[Date]),  ForUserID, EntityID, ProjectID,
sum(CASE WHEN BillingStatusID = 0  AND isnull(WT.Value,'') not like '%No Cost%' AND isnull(WT.Value,'') not like '%Leave%' AND isnull(WT.Value,'') NOT like '%Holiday%' THEN (DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END)  as [TotalBillableHrs],
sum(CASE WHEN BillingStatusID <> 4  AND isnull(WT.Value,'') not like '%No Cost%' AND isnull(WT.Value,'') not like '%Leave%' AND isnull(WT.Value,'') NOT like '%Holiday%' THEN (DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END) as [TotalCostHrs]
FROM
	(	
		--Timesheets not yet authorised
		SELECT  TimesheetID, ForUserID, ProjectID, ModuleID,DevApptStatus,[Date],EndDate,EntityID,Notes,[Subject],DA.GeneralDescription, null as [OverrideRate], 
		isnull(T.NeedInvoice,0) as [BillingStatusID], 
		1 as [LineStatusID]
		FROM DevAppointment DA
		LEFT JOIN (SELECT TimesheetID, DevApptID, NeedInvoice FROM Timesheet) T
			ON DA.DevApptID = T.DevApptID
		WHERE isnull(T.TimesheetID,0) NOT in (SELECT TimesheetID FROM TimesheetBilling)
		
		UNION ALL
		--Timesheets already authorised
		SELECT TimesheetID, UserID, ProjectID, ModuleID, null as [DevapptStatus], Timesheetdate, dateadd(n,TotalHours * 60.00 ,Timesheetdate),EntityID, Notes, [Subject], ClientRef , overriderate,isnull(BillingStatusID,0),isnull(LineStatusID,1)
		FROM TimesheetBilling
	) DA
LEFT JOIN (SELECT ModuleID, ModuleName,TimesheetReportCatID,[Status] FROM Modules) M
	ON DA.ModuleID = M.ModuleID
LEFT JOIN (SELECT * FROM Lookup) WT
	ON M.TimesheetReportCatID = WT.Lookupid
GROUP BY Year(DA.[Date]), Month(DA.[Date]),  ForUserID, EntityID, ProjectID



/***********************************************************************************************************
Calculate the hourly cost rate for timesheet data based on Cost To Company values
***********************************************************************************************************/
UPDATE #TempData
SET [CalculatedCostPerHour] = 
CASE WHEN isnull(TST.TotalCostHrsInMonth,0) = 0 
	THEN 
		0	
	ELSE
		CASE WHEN CostPerMonth is null THEN  T.CostPerHour ELSE (CostPerMonth / TST.TotalCostHrsInMonth) END
	END,
[CalculatedCostPerHourPayroll] = 
CASE WHEN isnull(TST.TotalCostHrsInMonth,0) = 0 
	THEN 
		0	
	ELSE
		(CostPerMonthPayroll / TST.TotalCostHrsInMonth) 
	END
FROM #TempData T
LEFT JOIN (SELECT UserID, TSYear, TSMonth, sum(isnull(TotalCostHrsInMonth,0)) as [TotalCostHrsInMonth]  FROM @Totals GROUP BY  UserID, TSYear, TSMonth ) TST
ON T.UserID = TST.UserID AND Year(T.[TSDate])  = TST.TSYear  AND Month(T.[TSDate])  = TST.TSMonth


/***********************************************************************************************************
Calculate the hourly billing rate for timesheet data based on billing type
***********************************************************************************************************/
--9: Billing based on cost to company + value
UPDATE #TempData SET 
[CalculatedRatePerHour] =  ( isnull(T.[Rate],0) + isnull(T.CostPerHour,0)),
[Rate] =   ( isnull(T.[Rate],0) + isnull(T.CostPerHour,0))
FROM #TempData T
WHERE BillingTypeID = 9

--8: Billing based on cost to company + markup %
UPDATE #TempData SET 
[CalculatedRatePerHour]  =  round( (isnull(T.[Rate],0) / 100 + 1) * T.CostPerHour,2),
[Rate] =  round( (isnull(T.[Rate],0) / 100 + 1) * T.CostPerHour,2)
FROM #TempData T
WHERE BillingTypeID = 8

--7: Internal project, so no value
UPDATE #TempData SET 
[CalculatedRatePerHour] = 0,
[Rate] = 0,
[CalculatedCostPerHour]  = 0,
[CalculatedCostPerHourPayroll] = 0,
[CostPerHour]  = 0,
[CostPerMonth] = 0,
[CostPerMonthPayroll] = 0
FROM #TempData T
WHERE BillingTypeID = 7

--6: Split billing across all selected projects for all selected users for client
UPDATE #TempData SET 
[CalculatedRatePerHour]  = 
CASE WHEN isnull( TTB.[TotalBillableHours],0) = 0 
	THEN
		0
	ELSE
		T.[Rate] / TTB.[TotalBillableHours]
	END
FROM #TempData T
LEFT JOIN (	SELECT  EntityID, Rate, sum( BillableHours) as [TotalBillableHours], year(TsDate) as [TSYear], month(TSDate) as [TSMonth] , RateStartDate,RateEndDate
			FROM #TempData  WHERE BillingTypeID = 6
			GROUP BY EntityID, Rate, year(TsDate), month(TSDate), RateStartDate,RateEndDate) TTB
	ON  T.EntityID = TTB.EntityID AND T.Rate = TTB.Rate AND Year(T.TSDate) = TTB.TSYear AND Month(T.TSDate) = TTB.TSMonth  AND T.RateStartDate = TTB.RateStartDate AND T.RateEndDate = TTB.RateEndDate 
WHERE T.BillingTypeID = 6


--2: Split billing across single project
UPDATE #TempData SET 
[CalculatedRatePerHour] = 
CASE WHEN isnull(TTB.[TotalBillableHours],0) = 0 
	THEN
		0
	ELSE
		T.[Rate] / TTB.[TotalBillableHours]
	END
FROM #TempData T
LEFT JOIN (	SELECT ProjectID, Rate, sum( BillableHours) as [TotalBillableHours], year(TsDate) as [TSYear], month(TSDate) as [TSMonth]  , RateStartDate,RateEndDate
			FROM #TempData  WHERE BillingTypeID = 2
			GROUP BY ProjectID, Rate, year(TsDate), month(TSDate) , RateStartDate,RateEndDate) TTB
	ON  T.ProjectID = TTB.ProjectID AND T.Rate = TTB.Rate AND Year(T.TSDate) = TTB.TSYear AND Month(T.TSDate) = TTB.TSMonth AND T.RateStartDate = TTB.RateStartDate AND T.RateEndDate = TTB.RateEndDate 
WHERE BillingTypeID = 2


--1: Billing based on user monthly rate
UPDATE #TempData SET 
[CalculatedRatePerHour] = 
CASE WHEN isnull(TTB.[TotalBillableHours],0) = 0 
	THEN
		0
	ELSE
		T.[Rate] / TTB.[TotalBillableHours]
	END
FROM #TempData T
LEFT JOIN (	SELECT UserID, ProjectID, Rate, sum( BillableHours) as [TotalBillableHours], year(TsDate) as [TSYear], month(TSDate) as [TSMonth] , RateStartDate,RateEndDate 
			FROM #TempData  WHERE BillingTypeID = 1
			GROUP BY UserID, ProjectID, Rate, year(TsDate), month(TSDate) , RateStartDate,RateEndDate) TTB
	ON T.USerID = TTB.UserID AND T.ProjectID = TTB.ProjectID AND T.Rate = TTB.Rate AND Year(T.TSDate) = TTB.TSYear AND Month(T.TSDate) = TTB.TSMonth AND T.RateStartDate = TTB.RateStartDate AND T.RateEndDate = TTB.RateEndDate 
WHERE BillingTypeID = 1


--0: Billing based on user hourly rate
UPDATE #TempData SET 
[CalculatedRatePerHour]  =  [Rate]
WHERE BillingTypeID =0


/***********************************************************************************************************/




--Create Report Table
DECLARE @TSReport TABLE
(
[UserName] varchar(1000),
[StaffBusinessUnit] varchar(1000) collate Database_Default,
[ProjectBusinessUnit] varchar(1000) collate Database_Default,
[StaffNum] varchar(50) collate Database_Default,
[Module] varchar(1000) collate Database_Default,
[Date] datetime,
[Hours] decimal(18,2),
[TotalBillableEntityHrs] decimal(18,2),
[BillingTypeID] int,
[BillingType] varchar(1000) collate database_default,
[BillingStatusID] int,
[CostPerHour] decimal(18,2),
[CalcCostPerHour] decimal(18,2),
[CapturedCost] decimal(18,2),
[CostToCompanyTotal] decimal(18,2),
[Rate] decimal(18,2),
[CapturedRate] decimal(18,2),
[Total Rate] decimal(18,2),
[Chargeable] decimal(18,2),
[Rank1] decimal(18,2),
[Rank2] varchar(1000) collate Database_Default,
[Rank3] varchar(1000) collate Database_Default,
[BillableHours] decimal(18,2),
[NonBillableHours] decimal(18,2),
[TimeOffHours] decimal(18,2),
[NoCostHours] decimal(18,2),
[GP] decimal(18,2),
[GPPercent] decimal(18,2),
[EntityID] int,
[ProjectID] int,
[UserID] int,
[Currency] varchar(50) collate database_default,
[ROE] float,
[IsDuplicate] bit,
[IsPermanent] bit,
[RateValidFrom] date,
[RateValidTo] date
)


--Details (Rank 3)
INSERT INTO @TSReport ([UserName], [StaffNum], [StaffBusinessUnit], [ProjectBusinessUnit], [Module] , [Date],[Hours], [BillingType], [CostPerHour] ,[CalcCostPerHour],[CapturedCost], [CostToCompanyTotal], [Rate], [CapturedRate], [Total Rate],Rank3,Rank2,Rank1,
[BillableHours],[NonBillableHours], TimeOffHours, [NoCostHours], EntityID, BillingTypeID, BillingStatusID,[ProjectID],UserID, Currency, ROE, [IsDuplicate],[IsPermanent],[RateValidFrom],[RateValidTo] )
SELECT 
Staff as [Description], 
[Staff No],
[StaffBusinessUnit],[BusinessUnit] , 
Module as [Module], convert(varchar,T.TSDate,111) as [Date],
sum([Hours]),
CASE BillingTypeID 
                  WHEN 0 THEN 'Hourly Staff Rate'
                  WHEN 1 THEN 'Fixed Monthly Rate'
                  WHEN 2 THEN 'Fixed Project Rate'
                  WHEN 3 THEN 'Milestone Based'
                  WHEN 4 THEN 'Adhoc'
                  WHEN 5 THEN 'SLA'
                  WHEN 6 THEN 'Fixed Client Rate'
                  WHEN 7 THEN 'Internal'
                  WHEN 8 THEN 'Cost Plus MU%'
                  WHEN 9 THEN 'Cost Plus Value'
END as [Billing Type],
T.[CostPerHour]  as [CostPerHour] ,
T.CalculatedCostPerHour as [CalcCostPerHour],
isnull(T.CostPerMonth,T.[CostPerHour]) as [CapturedCost],
T.CalculatedCostPerHour * sum(isnull(T.[Hours],0) - isnull([NoCostHours],0) ) as [TotalCost],
isnull(T.[CalculatedRatePerHour],0) as [CalculatedRate],
ISNULL(T.[Rate],0) as [CapturedRate],
ISNULL(T.[CalculatedRatePerHour] ,0) * sum([BillableHours])  as [Total Rate],
CASE 
      WHEN @GroupBy = 'Business Unit' THEN StaffBusinessUnit 
      WHEN @GroupBy = 'Business Unit and Client' THEN  isnull(StaffBusinessUnit,'Unknown') + '#' +  Company + '#' + Project
      WHEN @GroupBy = 'Client' THEN Company 
      WHEN @GroupBy = 'Project' THEN Company
      WHEN @GroupBy = 'User Name' THEN Staff
END as [Rank3],
CASE 
      WHEN @GroupBy = 'Business Unit' THEN StaffBusinessUnit 
      WHEN @GroupBy = 'Business Unit and Client' THEN StaffBusinessUnit 
      WHEN @GroupBy = 'Client' THEN Company 
      WHEN @GroupBy = 'Project' THEN Project
      WHEN @GroupBy = 'User Name' THEN Staff
END as [Rank2],
3 as [Rank1],
sum([BillableHours]) as [BillableHours],
sum([NonBillableHours]) as [NonBillableHours] ,
sum([TimeOffHours]) as [TimeOffHours] ,
sum(isnull([NoCostHours],0)) AS [NoCostHours],
T.EntityID, BillingTypeID,BillingStatusID,T.[ProjectID], T.UserID,
ER.Currency,
ER.ROE,
CASE WHEN max(T.[DuplicateCount]) > 1 THEN 1 ELSE 0 END as [IsDuplicate],
T.[IsPermanent],
T.RateStartDate,
T.RateEndDate 
FROM #TempData T
LEFT JOIN (SELECT EntityID, Currency FROM Entity) E
      ON T.EntityID = E.EntityID
LEFT JOIN (SELECT ExchangeRateID, Currency, Rate As [ROE], IsDefault FROM ExchangeRates) ER
      ON (E.Currency = ER.ExchangeRateID) OR (isnull(E.Currency,0) = 0 AND ER.IsDefault =1)
Group By  [CostPerHour],T.CostPerMonth ,T.[Rate],Staff, [Staff No], Company,[Project No],Project, BusinessUnit,BillingTypeID,BillingStatusID,[StaffBusinessUnit], T.[EntityID], BillingTypeID,T.[ProjectID], T.UserID, ER.Currency, ER.ROE , T.IsPermanent, T.CalculatedCostPerHour, T.CalculatedRatePerHour 
,Module,convert(varchar,T.TSDate,111), RateStartDate, RateEndDate 

UPDATE @TSReport
SET [Rate] = [Rate] * isnull(ROE,1),
[Total Rate]  = [Total Rate] * ROE,
[CalcCostPerHour] = [CostToCompanyTotal] * CASE WHEN ([Hours] - [NoCostHours])  <> 0 THEN 1 / ([Hours] -[NoCostHours]) ELSE 0 END


UPDATE @TSReport
SET GP =  CASE WHEN isnull([Total Rate],0) > 0 THEN isnull([Total Rate],0) - isnull(CostToCompanyTotal,0) ELSE 0 END ,
GPPercent = CASE WHEN isnull([Total Rate],0) > 0 AND   isnull(CostToCompanyTotal,0) > 0 THEN ((isnull([Total Rate],0) - isnull(CostToCompanyTotal,0)) /  isnull([Total Rate],0)) * 100 ELSE 0 END




--Final Report
        --Details
		SELECT 
		LD.Value as [Division],
		E.EntityID, E.AccountNum as [ClientAccount], E.Company as [ClientName], 
		[ProjectBusinessUnit], P.ProjectName as [ProjectName],
		TS.Module as [WorkCode],
		P.PoNum as [OrderNo],
		N.Note as [Notes],
		[StaffBusinessUnit] as [UserBusinessUnit],TS.UserID,[UserName], CASE isnull(Ts.IsPermanent ,0) WHEN 0 THEN 'Contractor' ELSE 'Permanent' END as [StaffType],
		convert(varchar,TS.[Date] ,111) as [Date],
		LBS.Value as [BillableStatus],
		TS.[Hours] as [TotalHours], BillableHours,NonBillableHours,TimeOffHours, [NoCostHours], BillingType,RateValidFrom, RateValidTo , Currency,ROE, TS.CapturedCost as [CostToCompany], TS.CalcCostPerHour as [CalcHourlyCost],TS.CapturedCost , TS.Rate as [BillingRate], TS.CapturedRate, CostToCompanyTotal, GP, TS.[Total Rate],GPPercent,
		CASE WHEN IsDuplicate = 1 THEN 'Check duplicate rate' ELSE CASE WHEN [BillableHours] > 0 AND [BillingType] Not LIKE '%Internal%' AND ISNULL( [BillingType],'') <>'' AND ISNULL([Rate],0) = 0 THEN 'Check zero rate' ELSE '' END END as [Comments]
		FROM @TSReport TS
		LEFT JOIN (SELECT EntityID, Company, AccountNum FROM Entity) E
			ON TS.EntityID = E.EntityID
		LEFT JOIN (SELECT ProjectID, ProjectNum, ProjectName, DivID,PoNum FROM Projects) P
			ON TS.ProjectID = P.ProjectID
		LEFT JOIN Lookup LD
			ON P.DivId = LD.Lookupid
		LEFT JOIN (SELECT max(NoteID) as [NoteID], EntityID, ProjectID FROM Notes N LEFT JOIN Lookup LNT ON N.NoteTypeID = LNT.LookupID WHERE LNT.Value like '%billing%' group by EntityID, ProjectID ) NM
			ON TS.EntityID = NM.EntityID AND TS.ProjectID = NM.ProjectID
		LEFT JOIN (SELECT NoteID, isnull([Description], [Subject]) as [Note] FROM Notes) N
			ON NM.NoteID = N.NoteID
		LEFT JOIN (SELECT LookupID, Value FROM Lookup WHERE Class LIKE 'Billing Status' 
                                             UNION ALL SELECT 0, 'Billable' 
                                             UNION ALL SELECT 1, 'Non-Billable'
                                             UNION ALL SELECT 2, 'In Progress'
                                             UNION ALL SELECT 3, 'Overtime'
                                             UNION ALL SELECT 4, 'Non-Billable, No Cost' 
				) LBS
			ON TS.BillingStatusID = LBS.LookupID 
		WHERE isnull(TS.[Hours],0) <> 0 
		ORDER BY [DAte], E.Company, P.ProjectName, TS.Module,TS.UserName
        

SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO