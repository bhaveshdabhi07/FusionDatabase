SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_RPT_TimesheetBilling]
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


--Created by : Hal Fynn
--Created date : 2019/09/20 11:51
--Last modified by : Dylan Auton
--Last modified : 2021/08/17 13:50


SET ANSI_WARNINGS OFF
SET NOCOUNT ON

--CV_BillingReport_BU
--Temp Table for collecting timesheet data, cost rates, and project rates
IF OBJECT_ID('tempdb..#TempData') IS NOT NULL
BEGIN
DROP TABLE #TempData
END
CREATE TABLE #TempData
(
[TimesheetID] bigint,
[DuplicateCount] int,
[TSDate] date,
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
[StaffBusinessUnit] varchar(1000),
[EntityID] int,
[ProjectID] int,
[UserID] int,
[IsPermanent] bit
)

--Populate Temp Table
INSERT INTO #TempData
SELECT
	DA.TimesheetID,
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
	
	max(CASE WHEN isnull(RCR.IsFixedWeeklyRate,0) =1 THEN 11 ELSE CASE WHEN isnull(RCR.IsFixedDailyRate,0) =1 THEN 10 ELSE CASE WHEN isnull(RCR.IsCostPlusValue,0) =1 THEN 9 ELSE CASE WHEN isnull(RCR.IsCostPlusMarkup,0) = 1 THEN 8 ELSE CASE WHEN [BillingTypeID] = 7 THEN 7 ELSE CASE WHEN  (RCA.ConsultantID) is not null THEN 6 ELSE CASE WHEN [BillingTypeID]= 2 THEN 2 ELSE CASE WHEN isnull(RCR.IsFixedMonthlyRate,0) =1 THEN 1 ELSE CASE WHEN isnull(RCR.IsFixedMonthlyRate,0) =0 THEN  0 END END END END END END END END END) as [BillingTypeID],  
	-- 0=hourly rate per user, 1=fixed rate per user (regardless of hours), 2=fixed rate per project, 3=Milestone based, 4=Adhoc, 5=SLA, 6=Fixed Client Rate, 7=Internal, 8=CTC + Markup%, 9=CTC + Value ,10 daily rate, 11 weeky rate
	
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
) SL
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
LEFT JOIN (SELECT ProjectID, ModuleID, ConsultantID, RateAmount as [RateAmount], IsFixedMonthlyRate, IsCostPlusMarkup, IsCostPlusValue,IsFixedWeeklyRate,IsFixedDailyRate, ValidFrom, ValidTo FROM RateCardAmount WHERE isnull(IsCostToCompany,0) = 0 AND isnull(RateAmount,0) > 0 ) RCR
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
WHERE
DA.[Date] between @DateFrom and dateadd(day,1,@DateTo)
AND P.DivID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)
AND (isnull(E.accountnum,'')  + ' ' + isnull(E.Company,'')  Like  '%' + @FilterClient +'%')
AND (isnull(P.ProjectNum,'') + ' ' + isnull(P.ProjectName,'' ) Like '%' + @FilterProject  + '%'  )
AND (Charindex( ',' + convert(varchar,isnull(P.DivID,0 )) +',' , ',' + @FilterDivsionIDs + ','  ) > 0 OR @FilterDivsionIDs ='')
AND (CharIndex( ',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @FilterBusinessUnitIDs + ',') > 0 OR @FilterBusinessUnitIDs = '' )
AND (Charindex( ',' + convert(varchar,isnull(DA.ForUserId,0 )) +',' , ',' + @FilterUserIDs + ','  ) > 0 OR @FilterUserIDs = '')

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

--11: Billing based on user weekly rate
UPDATE #TempData SET 
[CalculatedRatePerHour] = 
CASE WHEN isnull(TTB.[TotalBillableHours],0) = 0 
	THEN
		0
	ELSE
		T.[Rate] / TTB.[TotalBillableHours]
	END
FROM #TempData T
LEFT JOIN (   SELECT UserID, ProjectID, Rate, sum( BillableHours) as [TotalBillableHours], year(TsDate) as [TSYear], DATEPART(ww,TSDate) as [TSWeek] , RateStartDate,RateEndDate 
                      FROM #TempData  WHERE BillingTypeID = 1
                      GROUP BY UserID, ProjectID, Rate, year(TsDate), DATEPART(ww,TSDate), RateStartDate, RateEndDate) TTB
       ON T.USerID = TTB.UserID AND T.ProjectID = TTB.ProjectID AND T.Rate = TTB.Rate 
              AND Year(T.TSDate) = TTB.TSYear  
			  AND DATEPART(ww,T.TSDate) = TTB.TSWeek
              AND T.RateStartDate = TTB.RateStartDate 
			  AND T.RateEndDate = TTB.RateEndDate 
WHERE BillingTypeID = 11

--10: Billing based on user daily rate
UPDATE #TempData SET 
[CalculatedRatePerHour] = 
CASE WHEN isnull(TTB.[TotalBillableHours],0) = 0 
	THEN
		0
	ELSE
		T.[Rate] / TTB.[TotalBillableHours]
	END
FROM #TempData T
LEFT JOIN (   SELECT UserID, ProjectID, Rate, sum( BillableHours) as [TotalBillableHours], year(TsDate) as [TSYear], DATEPART(ww,TSDate) as [TSWeek] , DAY(TSDate) as [TSDay] , RateStartDate,RateEndDate 
                      FROM #TempData  WHERE BillingTypeID = 1
                      GROUP BY UserID, ProjectID, Rate, year(TsDate), DATEPART(ww,TSDate), DAY(TSDate), RateStartDate, RateEndDate) TTB
       ON T.USerID = TTB.UserID AND T.ProjectID = TTB.ProjectID AND T.Rate = TTB.Rate 
              AND Year(T.TSDate) = TTB.TSYear  
			  AND DATEPART(ww,T.TSDate) = TTB.TSWeek 
			  AND DAY(T.TSDate) = TTB.TSDay
              AND T.RateStartDate = TTB.RateStartDate 
			  AND T.RateEndDate = TTB.RateEndDate 
WHERE BillingTypeID = 10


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
LEFT JOIN ( SELECT  EntityID, Rate, sum( BillableHours) as [TotalBillableHours], year(TsDate) as [TSYear], month(TSDate) as [TSMonth] , RateStartDate,RateEndDate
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
LEFT JOIN ( SELECT ProjectID, Rate, sum( BillableHours) as [TotalBillableHours], year(TsDate) as [TSYear], month(TSDate) as [TSMonth]  , RateStartDate,RateEndDate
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
LEFT JOIN ( SELECT UserID, ProjectID, Rate, sum( BillableHours) as [TotalBillableHours], year(TsDate) as [TSYear], month(TSDate) as [TSMonth] , RateStartDate,RateEndDate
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
IF OBJECT_ID('tempdb..#TSReport') IS NOT NULL
BEGIN
DROP TABLE #TSReport
END
CREATE TABLE #TSReport
(
[ID] varchar(1000),
[TimesheetID] bigint,
[Doc. Full Description] varchar(2000),
[User Name] varchar(1000),
[Staff Business Unit] varchar(1000),
[Project Business Unit] varchar(1000),
[Staff No.] varchar(50)  ,
[Staff Type] varchar (100),
[Client Account] varchar (1000),
[Client] varchar (4000),
[Project No.] varchar(4000),
[Project] varchar(4000),
[Module] varchar(4000),
[Date] datetime,
[Hours] decimal(18,2),
[Total Billable Client Hrs] decimal(18,2),
[BillingTypeID] int,
[Billing Type] varchar(1000) ,
[Cost Per Hour] decimal(18,2),
[Calc Cost Per Hour] decimal(18,2),
[Calc Cost Per Hour Payroll] decimal(18,2),
[Captured Cost] decimal(18,2),
[Captured Cost Payroll] decimal(18,2),
[Cost To Company Total] decimal(18,2),
[Cost To Company Total Payroll] decimal(18,2),
[Rate] decimal(18,2),
[Captured Rate] decimal(18,2),
[Rate Valid From] date,
[Rate Valid To] date,
[Total Rate] decimal(18,2),
[Chargeable] decimal(18,2),
[Billable Hours] decimal(18,2),
[NonBillable Hours] decimal(18,2),
[Time Off Hours] decimal(18,2),
[No Cost Hours] decimal(18,2),
[GP] decimal(18,2),
[GP Payroll] decimal(18,2),
[GP Percent] decimal(18,2),
[GP Percent Payroll] decimal(18,2),
[EntityID] int,
[ProjectID] int,
[UserID] int,
[Currency] varchar(50)  ,
[ROE] float,
[IsDuplicate] bit,
[IsPermanent] bit
)


--Details  
INSERT INTO #TSReport ([ID],[TimesheetID],[Doc. Full Description],[User Name], [Staff No.], [Staff Business Unit], [Project Business Unit], [Module] , [Date], [Hours], [Billing Type], [Cost Per Hour] ,[Calc Cost Per Hour],[Calc Cost Per Hour Payroll],
[Captured Cost], [Captured Cost Payroll], [Cost To Company Total],[Cost To Company Total Payroll], [Rate], [Captured Rate], [Rate Valid From], [Rate Valid To], [Total Rate],
[Billable Hours],[NonBillable Hours], [Time Off Hours], [No Cost Hours], EntityID, BillingTypeID,[ProjectID],UserID, Currency, ROE, [IsDuplicate],[IsPermanent],
[Client Account], [Client], [Project No.], [Project],[Staff Type] )
SELECT
'0#' + convert(varchar,TimesheetID)+ '#Timesheet' as [ID],
[TimesheetID],
convert(varchar,TSDate,111) + ' - Timesheet ' + convert(varchar,TimesheetID)  as [Doc. Full Description],
Staff as [Description],
[Staff No],
isnull([StaffBusinessUnit],'Not set') as [StaffBusinessUnit],
isnull([BusinessUnit],'') as [BusinessUnit] ,  
isnull(Module,'Not set') as [Module],
[TSDate],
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
				  WHEN 10 THEN 'Fixed Daily Rate'
				  WHEN 11 then 'Fixed Weekly Rate'
END as [Billing Type],
isnull(T.[CostPerHour],0)  as [CostPerHour] ,
isnull(T.CalculatedCostPerHour,0) as [CalcCostPerHour],
isnull(T.[CalculatedCostPerHourPayroll],0) as [CalculatedCostPerHourPayroll],
isnull(T.CostPerMonth,isnull(T.[CostPerHour],0)) as [CapturedCost],
isnull(T.CostPerMonthPayroll,0 ) as [CapturedCostPayroll],
isnull(T.CalculatedCostPerHour,0) * sum(isnull(T.[Hours],0) - isnull([NoCostHours],0) ) as [CostToCompanyTotal],
isnull(T.CalculatedCostPerHourPayroll,0) * sum(isnull(T.[Hours],0) - isnull([NoCostHours],0) ) as [CostToCompanyTotalPayroll],
isnull(T.[CalculatedRatePerHour],0) as [CalculatedRate],
isnull(T.[Rate],0) as [CapturedRate],
convert(varchar,T.RateStartDate ,111),
convert(varchar,T.RateEndDate ,111),
isnull(T.[CalculatedRatePerHour] ,0) * sum(isnull([BillableHours],0))  as [Total Rate],
sum(isnull([BillableHours],0)) as [BillableHours],
sum(isnull([NonBillableHours],0)) as [NonBillableHours] ,
sum(isnull([TimeOffHours],0)) as [TimeOffHours] ,
sum(isnull([NoCostHours],0)) AS [NoCostHours],
T.EntityID, BillingTypeID,T.[ProjectID], T.UserID,
ER.Currency,
ER.ROE,
CASE WHEN max(T.[DuplicateCount]) > 1 THEN 1 ELSE 0 END as [IsDuplicate],
T.[IsPermanent],
T.[Acc No]  , t.Company , t.[Project No] , t.[Project] ,
CASE isnull(T.IsPermanent ,0) WHEN 0 THEN 'Contractor' ELSE 'Permanent' END as [Staff Type]
FROM #TempData T
LEFT JOIN (SELECT EntityID, Currency  FROM Entity) E
      ON T.EntityID = E.EntityID
LEFT JOIN (SELECT ExchangeRateID, Currency, Rate As [ROE], IsDefault FROM ExchangeRates) ER
      ON (E.Currency = ER.ExchangeRateID) OR (isnull(E.Currency,0) = 0 AND ER.IsDefault =1)
Group By  [TimesheetID],[CostPerHour],T.CostPerMonth ,T.CostPerMonthPayroll ,T.[Rate],Staff, [Staff No], Module,[TSDate], Company,T.[Acc No],
[Project No],Project, BusinessUnit,BillingTypeID,[StaffBusinessUnit], T.[EntityID], BillingTypeID,T.[ProjectID], T.UserID, ER.Currency,
ER.ROE , T.IsPermanent, T.CalculatedCostPerHour, T.[CalculatedCostPerHourPayroll], T.CalculatedRatePerHour, T.RateStartDate, T.RateEndDate


UPDATE #TSReport
SET [Rate] = [Rate] * isnull(ROE,1),
[Total Rate]  = isnull([Total Rate],0) * isnull(ROE,1),
[Calc Cost Per Hour] = [Cost To Company Total] * CASE WHEN ([Hours] - [No Cost Hours])  <> 0 THEN 1 / ([Hours] -[No Cost Hours]) ELSE 0 END


UPDATE #TSReport
SET GP =  CASE WHEN isnull([Total Rate],0) > 0 THEN isnull([Total Rate],0) - isnull([Cost To Company Total],0) ELSE 0 END ,
[GP Payroll]  =  CASE WHEN isnull([Total Rate],0) > 0 THEN isnull([Total Rate],0) - isnull([Cost To Company Total Payroll],0) ELSE 0 END ,
[GP Percent]  = CASE WHEN isnull([Total Rate],0) > 0 AND   isnull([Cost To Company Total],0) > 0 THEN ((isnull([Total Rate],0) - isnull([Cost To Company Total],0)) /  isnull([Total Rate],0)) * 100 ELSE 0 END,
[GP Percent Payroll]  = CASE WHEN isnull([Total Rate],0) > 0 AND   isnull([Cost To Company Total Payroll],0) > 0 THEN ((isnull([Total Rate],0) - isnull([Cost To Company Total Payroll],0)) /  isnull([Total Rate],0)) * 100 ELSE 0 END

DROP TABLE #TempData



/*******************************************************************************************************
--Final Report
*******************************************************************************************************/

SELECT * FROM #TSReport
DROP TABLE #TSReport

SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO