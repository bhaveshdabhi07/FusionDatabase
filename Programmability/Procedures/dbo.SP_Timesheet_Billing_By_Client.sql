SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Timesheet_Billing_By_Client]
(
@Start AS INT,
@Length AS INT,        
@SortBy as int ,        
@SortOrder as  Varchar(8000),  
@DateFrom datetime,
@DateTo datetime,
@Wildcard nvarchar(max),
@Division nvarchar(max),
@BusinessUnit nvarchar(max),
@KeyIDs nvarchar(max) = null
)
AS

----------------------------------------------------
--Created by : Freddy Schlechter
--Created Date : 2021-07-12
----------------------------------------------------

--CV_BillingReport_BU
SET ANSI_WARNINGS OFF
SET NOCOUNT ON

IF @Length = -1 Set @Length = 2147483647  

--DECLARE @DateFrom datetime = '2021-12-01'
--DECLARE @DateTo datetime = '2021-12-31'


DECLARE @GroupBy as varchar(50) --Client, Project, Business Unit, User Name, Business Unit and Client
DECLARE @UsePayrollCost as bit
SET @GroupBy = 'Client'
SET @UsePayrollCost =  0

--CV_BillingReport_BU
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
[StaffPicture] varchar(5000),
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
count(DA.Timesheetid),
DA.Date,
isnull(E.AccountNum, E.EntityID),
isnull(E.Company,''),
isnull(P.ProjectNum,convert(varchar,P.ProjectID)),
isnull(P.ProjectName,''),
isnull(M.ModuleName,''),
isnull(S.StaffNum,S.StaffID),
S.Staff,
S.StaffPicture,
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
CASE WHEN isnull(IsHourlyContractor,0) = 0 THEN CTC.EstMonthlyCost * isnull(CTCER.Rate,1) ELSE null  END as [CostPerMonth],
CASE WHEN @UsePayrollCost = 1 THEN isnull(APE.[PurePayroll],0) ELSE 0 END as [CostPerMonthPayroll],
ISNULL(LBusUnit.Value, '') AS [BusinessUnit],
CASE WHEN BillingStatusID = 0  AND isnull(WT.Value,'') not like '%No Cost%' AND isnull(WT.Value,'') not like '%Leave%' AND isnull(WT.Value,'') NOT like '%Holiday%' THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [BillableHours],
CASE WHEN BillingStatusID <> 0  AND isnull(WT.Value,'') not like '%Leave%' AND isnull(WT.Value,'') NOT like '%Holiday%' THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [NonBillableHours],
CASE WHEN isnull(WT.Value,'') like '%Leave%' OR isnull(WT.Value,'') like '%Holiday%'  THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [TimeOffHours],
CASE WHEN BillingStatusID = 4 THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0.0 END as [NoCostHours],
max(CASE WHEN isnull(RCR.IsFixedWeeklyRate,0) =1 THEN 11 ELSE CASE WHEN isnull(RCR.IsFixedDailyRate,0) =1 THEN 10 ELSE CASE WHEN isnull(RCR.IsCostPlusValue,0) =1 THEN 9 ELSE CASE WHEN isnull(RCR.IsCostPlusMarkup,0) = 1 THEN 8 ELSE CASE WHEN [BillingTypeID] = 7 THEN 7 ELSE CASE WHEN  (RCA.ConsultantID) is not null THEN 6 ELSE CASE WHEN [BillingTypeID]= 2 THEN 2 ELSE CASE WHEN isnull(RCR.IsFixedMonthlyRate,0) =1 THEN 1 ELSE CASE WHEN isnull(RCR.IsFixedMonthlyRate,0) =0 THEN  0 END END END END END END END
END END) as [BillingTypeID],
-- 0=hourly rate per user, 1=fixed rate per user (regardless of hours), 2=fixed rate per project, 3=Milestone based, 4=Adhoc, 5=SLA, 6=Fixed Client Rate, 7=Internal, 8=CTC + Markup%, 9=CTC + Value,10 daily rate, 11 weeky rate  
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
LEFT JOIN (SELECT StaffID, CASE WHEN isnull(Nickname,'') = '' THEN Firstname ELSE NickName END + ' ' + isnull(surname,'') as [Staff],StaffPicture, StaffNum, JobDepartment,Departmentid, CASE WHEN isContractor = 1 OR isOther = 1 THEN 0 ELSE 1 END as [IsPermanent], DoNotShowOnBillingReport, CostToCompany  FROM Staff) S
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
LEFT JOIN (SELECT ProjectID, ModuleID, ConsultantID, RateAmount as [RateAmount], IsFixedMonthlyRate, IsCostPlusMarkup, IsCostPlusValue,IsFixedDailyRate,IsFixedWeeklyRate, ValidFrom, ValidTo FROM RateCardAmount WHERE isnull(IsCostToCompany,0) = 0 AND isnull(RateAmount,0) > 0 ) RCR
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
WHERE  /*(DA.ForUserID in (174)) AND*/ (DA.[Date] BETWEEN @DateFrom AND @DateTo) AND  (isnull(S.DoNotShowOnBillingReport,0) = 0 )  
AND (@Wildcard IS NULL OR S.Staff LIKE '%' + @Wildcard + '%' OR S.StaffNum LIKE '%' + @Wildcard + '%' OR E.Company LIKE '%' + @Wildcard + '%'
  OR E.AccountNum LIKE '%' + @Wildcard + '%' OR M.ModuleName LIKE '%' + @Wildcard + '%')
  AND (@Division IS NULL OR CharIndex(',' + convert(varchar,S.Departmentid) +',' ,  ',' + @Division + ',') > 0)
  AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)

GROUP BY Da.TimesheetID, isnull(E.AccountNum, E.EntityID), isnull(E.Company,''),isnull(P.ProjectNum,convert(varchar,P.ProjectID)),isnull(P.ProjectName,''),
isnull(S.StaffNum,S.StaffID),S.StaffPicture,S.Staff,DA.OverrideRate,  M.ModuleName, LBusUnit.Value,LineStatusID,RCC.[RateAmount],CTCER.Rate,CTC.EstHourlyCost,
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
                      FROM #TempData  WHERE BillingTypeID = 11  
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
                      FROM #TempData  WHERE BillingTypeID = 10  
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
DECLARE @TSReport TABLE
(
[UserName] varchar(1000),
[StaffBusinessUnit] varchar(1000) collate Database_Default,
[ProjectBusinessUnit] varchar(1000) collate Database_Default,
[StaffNum] varchar(50) collate Database_Default,
[StaffPicture] varchar(5000) collate Database_Default,
[Module] varchar(1000) collate Database_Default,
[Date] datetime,
[Hours] decimal(18,2),
[TotalBillableEntityHrs] decimal(18,2),
[BillingTypeID] int,
[BillingType] varchar(1000) collate database_default,
[CostPerHour] decimal(18,2),
[CalcCostPerHour] decimal(18,2),
[CalcCostPerHourPayroll] decimal(18,2),
[CapturedCost] decimal(18,2),
[CapturedCostPayroll] decimal(18,2),
[CostToCompanyTotal] decimal(18,2),
[CostToCompanyTotalPayroll] decimal(18,2),
[Rate] decimal(18,2),
[CapturedRate] decimal(18,2),
[RateValidFrom] date,
[RateValidTo] date,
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
[GPPayroll] decimal(18,2),
[GPPercent] decimal(18,2),
[GPPercentPayroll] decimal(18,2),
[EntityID] int,
[ProjectID] int,
[UserID] int,
[Currency] varchar(50) collate database_default,
[ROE] float,
[IsDuplicate] bit,
[IsPermanent] bit
)


--Details (Rank 3)
INSERT INTO @TSReport ([UserName], [StaffNum], [StaffPicture],[StaffBusinessUnit], [ProjectBusinessUnit], [Module] , [Hours], [BillingType], [CostPerHour] ,[CalcCostPerHour],[CalcCostPerHourPayroll],
[CapturedCost], [CapturedCostPayroll], [CostToCompanyTotal],[CostToCompanyTotalPayroll], [Rate], [CapturedRate], [RateValidFrom], [RateValidTo], [Total Rate],Rank3,Rank2,Rank1,
[BillableHours],[NonBillableHours], TimeOffHours, [NoCostHours], EntityID, BillingTypeID,[ProjectID],UserID, Currency, ROE, [IsDuplicate],[IsPermanent] )
SELECT
Staff as [Description],
[Staff No],
T.StaffPicture,
[StaffBusinessUnit],[BusinessUnit] , null /*Module*/ as [Module],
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
T.[CostPerHour]  as [CostPerHour] ,
T.CalculatedCostPerHour as [CalcCostPerHour],
T.[CalculatedCostPerHourPayroll] as [CalculatedCostPerHourPayroll],
isnull(T.CostPerMonth,T.[CostPerHour]) as [CapturedCost],
isnull(T.CostPerMonthPayroll,0 ) as [CapturedCostPayroll],
T.CalculatedCostPerHour * sum(isnull(T.[Hours],0) - isnull([NoCostHours],0) ) as [CostToCompanyTotal],
T.CalculatedCostPerHourPayroll * sum(isnull(T.[Hours],0) - isnull([NoCostHours],0) ) as [CostToCompanyTotalPayroll],
isnull(T.[CalculatedRatePerHour],0) as [CalculatedRate],
ISNULL(T.[Rate],0) as [CapturedRate],
convert(varchar,T.RateStartDate ,111),
convert(varchar,T.RateEndDate ,111),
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
T.EntityID, BillingTypeID,T.[ProjectID], T.UserID,
ER.Currency,
ER.ROE,
CASE WHEN max(T.[DuplicateCount]) > 1 THEN 1 ELSE 0 END as [IsDuplicate],
T.[IsPermanent]
FROM #TempData T
LEFT JOIN (SELECT EntityID, Currency FROM Entity) E
      ON T.EntityID = E.EntityID
LEFT JOIN (SELECT ExchangeRateID, Currency, Rate As [ROE], IsDefault FROM ExchangeRates) ER
      ON (E.Currency = ER.ExchangeRateID) OR (isnull(E.Currency,0) = 0 AND ER.IsDefault =1)
Group By  [CostPerHour],T.CostPerMonth ,T.CostPerMonthPayroll ,T.[Rate],Staff, [Staff No],StaffPicture, /*Module,*/ Company,[Project No],Project, BusinessUnit,BillingTypeID,[StaffBusinessUnit], T.[EntityID], BillingTypeID,T.[ProjectID], T.UserID, ER.Currency, ER.ROE , T.IsPermanent, T.CalculatedCostPerHour, T.[CalculatedCostPerHourPayroll], T.CalculatedRatePerHour, T.RateStartDate, T.RateEndDate


UPDATE @TSReport
SET [Rate] = [Rate] * isnull(ROE,1),
[Total Rate]  = [Total Rate] * ROE,
[CalcCostPerHour] = [CostToCompanyTotal] * CASE WHEN ([Hours] - [NoCostHours])  <> 0 THEN 1 / ([Hours] -[NoCostHours]) ELSE 0 END


UPDATE @TSReport
SET GP =  CASE WHEN isnull([Total Rate],0) > 0 THEN isnull([Total Rate],0) - isnull(CostToCompanyTotal,0) ELSE 0 END ,
GPPayroll =  CASE WHEN isnull([Total Rate],0) > 0 THEN isnull([Total Rate],0) - isnull(CostToCompanyTotalPayroll,0) ELSE 0 END ,
GPPercent = CASE WHEN isnull([Total Rate],0) > 0 AND   isnull(CostToCompanyTotal,0) > 0 THEN ((isnull([Total Rate],0) - isnull(CostToCompanyTotal,0)) /  isnull([Total Rate],0)) * 100 ELSE 0 END,
GPPercentPayroll = CASE WHEN isnull([Total Rate],0) > 0 AND   isnull(CostToCompanyTotalPayroll,0) > 0 THEN ((isnull([Total Rate],0) - isnull(CostToCompanyTotalPayroll,0)) /  isnull([Total Rate],0)) * 100 ELSE 0 END


DROP TABLE #TempData

/*******************************************************************************************************
--Final Report (No payroll costs shown)
*******************************************************************************************************/
IF @UsePayrollCost = 0
BEGIN
SELECT outtbl.* into #tmptbl
FROM (
SELECT
COUNT (*) OVER () AS [RowCount],
ROW_NUMBER() OVER (ORDER BY
B.Rank3, B.Rank2,B.Rank1, B.[UserName]
) AS [Key],*
FROM
(
SELECT
A.[Project Division] as ProjectDivision,
A.[Client Account Number] as ClientAccountNumber,
[Heading] as [Client],
A.Industry as [Industry],
[StaffNum] as [StaffNo],
[StaffPicture],
CASE
WHEN @GroupBy = 'User Name' THEN [StaffBusinessUnit]
ELSE [UserName]
END as [UserName],
CASE
WHEN @GroupBy = 'Business Unit' THEN [Client Name]
WHEN @GroupBy = 'Business Unit and Client' THEN [Client Name]
WHEN @GroupBy = 'Client' THEN [Project Name]
WHEN @GroupBy = 'Project' THEN [Client Name]
WHEN @GroupBy = 'User Name' THEN [Client Name]
END as [ProjectName],
CASE
WHEN @GroupBy = 'Business Unit' THEN [Project Name] collate database_default
WHEN @GroupBy = 'Business Unit and Client' THEN [Project Name] collate database_default
WHEN @GroupBy = 'Client' THEN [StaffBusinessUnit]
WHEN @GroupBy = 'Project' THEN [StaffBusinessUnit]
WHEN @GroupBy = 'User Name' THEN [Project Name] collate database_default
END as [BusinessUnit],
[Staff Type] as StaffType,
[Order No.] as OrderNo,
[Division] as [Region],
A.[Project Service Category] as ProjectServiceCategory,
A.[Project Service] as ProjectService,
A.[Delivery Manager] as DeliveryManager,
convert(money,[Hours],1) as [TotalHours],
convert(money,[BillableHours],1) as [BillableHours],
convert(money,[NonBillableHours],1) as [NonBillableHours],
convert(money,[TimeOffHours],1) as [TimeOffHours],
convert(money,[NoCostHours],1) as [NoCostHours],
[BillingType] as [BillingType],  
RateValidFrom as [RateValidFrom],
RateValidTo as [RateValidTo],
Currency,ROE,
convert(money,CostPerHour,1) as [HourlyCost],
convert(money,CalcCostPerHour,1) as [CalcHourlyCost],
convert(money,CapturedCost,1) as [CapturedCost],
convert(money,[Rate],1) as [HourlyBillingRate],
Currency + ' ' + convert(varchar,cast([A].[CapturedRate] as money),1) as [CapturedRate],
convert(money,[CostToCompanyTotal],1) as [TotalCost],
convert(money,[GP],1) as [GP],
convert(money,[Total Rate],1) as [TotalBilling],
convert(money,[GPPercent],1)  as [GPPerc],
convert(money,[Utilisation] * 100,1)  as [UtilisationInclTimeOff],
convert(money,[UtilisationEx] * 100,1)  as [UtilisationExclTimeOff],
Rank1,Rank2,Rank3,
A.Notes,
CASE WHEN IsDuplicate = 1 THEN 'Check duplicate rate' ELSE CASE WHEN [BillableHours] > 0 AND [BillingType] Not LIKE '%Internal%' AND ISNULL( [BillingType],'') <>'' AND ISNULL([Rate],0) = 0 THEN 'Check zero rate' ELSE '' END END as [Comments]
FROM (
--Details
SELECT PD.Value as [Project Division], isnull(Rank2,'Unknown') as [Heading], TS.[StaffNum],TS.StaffPicture, [UserName], Company as [Client Name],  E.accountnum as [Client Account Number], ISNULL(PSC.Value,'') as [Project Service Category], ISNULL(PS.Value,'') as [Project Service], ISNULL(PMANS.FirstName,'') + ' ' + ISNULL(PMANS.Surname,'') as [Delivery Manager],   [ProjectBusinessUnit],[StaffBusinessUnit], P.ProjectName as [Project Name], P.PoNum as [Order No.],LD.Value as [Division],
TS.[Hours], BillableHours, NonBillableHours, TimeOffHours, [NoCostHours], BillingType, Currency, CostPerHour,CalcCostPerHour,TS.CapturedCost,  TS.Rate, TS.CapturedRate, CostToCompanyTotal, GP, TS.[Total Rate],GPPercent,ROE,N.Note as [Notes],null as [Utilisation],null as [UtilisationEx],[IsDuplicate],
Rank2,Rank1, TS.[Rank3],
CASE isnull(Ts.IsPermanent ,0) WHEN 0 THEN 'Contractor' ELSE 'Permanent' END as [Staff Type],
TS.RateValidFrom, TS.RateValidTo, LID.Value as [Industry]
FROM @TSReport TS
LEFT JOIN (SELECT EntityID, Company, AccountNum, IndustryID FROM Entity) E
ON TS.EntityID = E.EntityID
LEFT JOIN (SELECT ProjectID, ProjectNum, ProjectName, DivID, PoNum, ProjPriority, ProjectReportCategoryID FROM Projects) P
ON TS.ProjectID = P.ProjectID
LEFT JOIN Lookup LD
ON P.DivId = LD.Lookupid
LEFT JOIN (SELECT max(NoteID) as [NoteID], EntityID, ProjectID FROM Notes N LEFT JOIN Lookup LNT ON N.NoteTypeID = LNT.LookupID WHERE LNT.Value like '%billing%' group by EntityID, ProjectID ) NM
ON TS.EntityID = NM.EntityID AND TS.ProjectID = NM.ProjectID
LEFT JOIN (SELECT NoteID, isnull([Description], [Subject]) as [Note] FROM Notes) N
ON NM.NoteID = N.NoteID
LEFT JOIN Lookup PD
ON P.DivID = PD.LookupID
LEFT JOIN (Select MAX(StaffID) as StaffID, ProjectID From ProjectManagers Group By ProjectID) PMAN
ON P.ProjectID = PMAN.ProjectID
Left Join Staff PMANS
ON PMAN.StaffID = PMANS.StaffID
Left Join Lookup PS
ON P.ProjPriority = PS.LookupID
Left Join Lookup PSC
ON P.ProjectReportCategoryID = PSC.LookupID
Left Join Lookup LID
ON E.IndustryID = LID.LookupID
WHERE isnull(TS.[Hours],0) <> 0

--UNION ALL

----Heading
--SELECT distinct '<B>' + CASE WHEN isnull(Rank2,'') = '' THEN 'Unknown' ELSE Rank2 End,null,null, null, null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null as [Utilisation],null as [UtilisationEx],null,
--Rank2, 2 as [Rank1],[Rank3],null, null, null
--FROM @TSReport TS
--WHERE isnull([Hours],0) <> 0
--AND @GroupBy <> 'Business Unit and Client'

--UNION ALL

----sub totals
--SELECT '<B>' + CASE WHEN isnull(TSR.Rank2,'') = '' THEN 'Unknown' ELSE TSR.Rank2 End + ' Total', 'Count ' + convert(varchar,[Usercount]),null,null, null,null,null,null,null,
--sum(isnull([Hours],0)),sum(isnull([BillableHours],0)),sum(isnull([NonBillableHours],0)),sum(isnull([TimeOffHours],0)),sum(isnull([NoCostHours],0)),null,null,null,null,null,null,null,sum(isnull([CostToCompanyTotal],0)),sum(isnull([GP],0)),sum(isnull([Total Rate],0)),
--CASE WHEN sum(isnull([Total Rate],0)) = 0  THEN 0 ELSE  (sum(isnull([GP],0)) / sum(isnull([Total Rate],0))) *100 END as [GP%],null, null as [Notes],
--sum(isnull([BillableHours],0)) / CASE WHEN sum(isnull([Hours],0)) <> 0 THEN sum(isnull([Hours],0)) ELSE sum(isnull([BillableHours],1))  END as [Utilisation],
--sum(isnull([BillableHours],0)) / CASE WHEN sum(isnull([Hours],0)) -sum(isnull([TimeOffHours],0)) <> 0 THEN sum(isnull([Hours],0)) - sum(isnull([TimeOffHours],0)) ELSE sum(isnull([Hours],0)) END   as [UtilisationEx],null,
--TSR.Rank2, 4 as [Rank1], TSR.[Rank3],null,null, null
--FROM @TSReport TSR
--LEFT JOIN (SELECT Count(Username) as [Usercount], Rank2 FROM (SELECT distinct UserName, Rank2 FROM @TSReport) A GROUP BY Rank2) TSRC
-- ON TSR.Rank2 = TSRC.Rank2
--WHERE isnull(TSR.[Hours],0) <> 0
--AND @GroupBy <> 'Business Unit and Client'
--GROUP BY TSR.Rank2,[Usercount], TSR.[Rank3]


--UNION ALL

----Grand totals
--SELECT '<BI>' +  'Grand Total', 'Count ' + convert(varchar,(TSRC.[UserCount])), null,null,null,null,null,null,null,
--sum(isnull([Hours],0)),sum(isnull([BillableHours],0)),sum(isnull([NonBillableHours],0)),sum(isnull([TimeOffHours],0)),sum(isnull([NoCostHours],0)),null,null,null,null,null,null,null,sum(isnull([CostToCompanyTotal],0)),sum(isnull([GP],0)),sum(isnull([Total Rate],0)),
--CASE WHEN sum(isnull([Total Rate],0)) = 0  THEN 0 ELSE  (sum(isnull([GP],0)) / sum(isnull([Total Rate],0))) *100 END as [GP%],null, null as [Notes],
--sum(isnull([BillableHours],0)) / CASE WHEN sum(isnull([Hours],0)) <> 0 THEN sum(isnull([Hours],0)) ELSE sum(isnull([BillableHours],0))  END as [Utilisation],
--sum(isnull([BillableHours],0)) / CASE WHEN sum(isnull([Hours],0)) -sum(isnull([TimeOffHours],0)) <> 0 THEN sum(isnull([Hours],0)) - sum(isnull([TimeOffHours],0)) ELSE sum(isnull([BillableHours],0))  END as [UtilisationEx],null,
--'ZZZZZZZZZZZZZ', 5 as [Rank1], 'ZZZZZZZZZZZZZ' as [Rank3],null, null,  null
--FROM @TSReport TSR
--LEFT JOIN (SELECT Count(Username) as [Usercount] FROM (SELECT distinct UserName FROM @TSReport) A) TSRC
-- ON 1=1
--WHERE isnull(TSR.[Hours],0) <> 0
--AND @GroupBy <> 'Business Unit and Client'
--GROUP BY TSRC.[UserCount]


)A
) B
) outtbl
SELECT C.*
FROM #tmptbl C
WHERE (@KeyIDs IS NULL OR CharIndex(',' + convert(varchar,C.[Key]) +',' ,  ',' + @KeyIDs + ',') > 0)
AND C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1)

Drop Table #tmptbl    
END

/*******************************************************************************************************
--Final Report (With payroll costs shown)
*******************************************************************************************************/
--IF @UsePayrollCost =1
--BEGIN

-- SELECT
-- [Heading] as [Client],  
-- [StaffNum] as [Staff No.],
-- CASE
-- WHEN @GroupBy = 'User Name' THEN [StaffBusinessUnit]
-- ELSE [UserName]
-- END as [User Name],
-- CASE
-- WHEN @GroupBy = 'Business Unit' THEN [Client Name]
-- WHEN @GroupBy = 'Business Unit and Client' THEN [Client Name]
-- WHEN @GroupBy = 'Client' THEN [Project Name]
-- WHEN @GroupBy = 'Project' THEN [Client Name]
-- WHEN @GroupBy = 'User Name' THEN [Client Name]
-- END as [Project Name],
-- CASE
-- WHEN @GroupBy = 'Business Unit' THEN [Project Name] collate database_default
-- WHEN @GroupBy = 'Business Unit and Client' THEN [Project Name] collate database_default
-- WHEN @GroupBy = 'Client' THEN [StaffBusinessUnit]
-- WHEN @GroupBy = 'Project' THEN [StaffBusinessUnit]
-- WHEN @GroupBy = 'User Name' THEN [Project Name] collate database_default
-- END as [Business Unit],
-- [Staff Type],
-- [Order No.],
-- [Division] as [Region],
-- convert(money,[Hours],1) as [Total Hours],
-- convert(money,[BillableHours],1) as [Billable Hours],
-- convert(money,[NonBillableHours],1) as [Non-Billable Hours],
-- convert(money,[TimeOffHours],1) as [Time Off Hours],
-- convert(money,[NoCostHours],1) as [No Cost Hours],
-- [BillingType] as [Billing Type],  
-- RateValidFrom as [Rate Valid From],
-- RateValidTo as [Rate Valid To],
-- Currency,ROE,
-- convert(money,CostPerHour,1) as [Captured Hourly Cost],
-- convert(money,CalcCostPerHour,1) as [Calc. Hourly Cost],
-- convert(money,CapturedCost,1) as [Captured Cost],
-- convert(money,CapturedCostPayroll,1) as [Payroll Cost],
-- convert(money,[Rate],1) as [Hourly Billing Rate],
-- Currency + ' ' + convert(varchar,cast([A].[CapturedRate] as money),1) as [Captured Billing Rate],
-- convert(money,[CostToCompanyTotal],1) as [Total Calc. Cost],
-- convert(money,[CostToCompanyTotalPayroll],1) as [Total Payroll Cost],
-- convert(money,[Total Rate],1) as [Total Billing],
-- convert(money,[GP],1) as [GP Calc.],
-- convert(money,[GPPayroll],1) as [GP Payroll],
-- convert(money,[GPPercent],1)  as [GP% Calc.],
-- convert(money,[GPPercentPayroll],1)  as [GP% Payroll],
-- convert(money,[Utilisation] * 100,1)  as [Utilisation Incl. Time Off],
-- convert(money,[UtilisationEx] * 100,1)  as [Utilisation Excl. Time Off],
-- A.Notes,
-- CASE WHEN IsDuplicate = 1 THEN 'Check duplicate rate' ELSE CASE WHEN [BillableHours] > 0 AND [BillingType] Not LIKE '%Internal%' AND ISNULL( [BillingType],'') <>'' AND ISNULL([Rate],0) = 0 THEN 'Check zero rate' ELSE '' END END as [Comments]
-- FROM (
-- --Details
-- SELECT CASE WHEN @GroupBy = 'Business Unit' OR @GroupBy = 'Business Unit and Client'  THEN isnull(Rank2,'Unknown') ELSE '' END as [Heading], [Staffnum], [UserName], Company as [Client Name], [ProjectBusinessUnit],[StaffBusinessUnit], P.ProjectName as [Project Name], P.PoNum as [Order No.],LD.Value as [Division],
-- TS.[Hours], BillableHours, NonBillableHours, TimeOffHours, [NoCostHours], BillingType, Currency, CostPerHour,CalcCostPerHour,TS.CapturedCost,  TS.CapturedCostPayroll, TS.Rate, TS.CapturedRate,TS.RateValidFrom, TS.RateValidTo, CostToCompanyTotal,[CostToCompanyTotalPayroll],  GP, GPPayroll, TS.[Total Rate],GPPercent,GPPercentPayroll,ROE,N.Note as [Notes],null as [Utilisation],null as [UtilisationEx],[IsDuplicate],
-- Rank2,Rank1, TS.[Rank3],
-- CASE isnull(Ts.IsPermanent ,0) WHEN 0 THEN 'Contractor' ELSE 'Permanent' END as [Staff Type]
-- FROM @TSReport TS
-- LEFT JOIN (SELECT EntityID, Company, AccountNum FROM Entity) E
-- ON TS.EntityID = E.EntityID
-- LEFT JOIN (SELECT ProjectID, ProjectNum, ProjectName, DivID, PoNum FROM Projects) P
-- ON TS.ProjectID = P.ProjectID
-- LEFT JOIN Lookup LD
-- ON P.DivId = LD.Lookupid
-- LEFT JOIN (SELECT max(NoteID) as [NoteID], EntityID, ProjectID FROM Notes N LEFT JOIN Lookup LNT ON N.NoteTypeID = LNT.LookupID WHERE LNT.Value like '%billing%' group by EntityID, ProjectID ) NM
-- ON TS.EntityID = NM.EntityID AND TS.ProjectID = NM.ProjectID
-- LEFT JOIN (SELECT NoteID, isnull([Description], [Subject]) as [Note] FROM Notes) N
-- ON NM.NoteID = N.NoteID
-- WHERE isnull(TS.[Hours],0) <> 0

-- UNION ALL

-- --Heading
-- SELECT distinct '<B>' + CASE WHEN isnull(Rank2,'') = '' THEN 'Unknown' ELSE Rank2 End,null,null,null,null, null, null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null as [Utilisation],null as [UtilisationEx],null,
-- Rank2, 2 as [Rank1],[Rank3],null
-- FROM @TSReport TS
-- WHERE isnull([Hours],0) <> 0
-- AND @GroupBy <> 'Business Unit and Client'

-- UNION ALL

-- --sub totals
-- SELECT '<B>' + CASE WHEN isnull(TSR.Rank2,'') = '' THEN 'Unknown' ELSE TSR.Rank2 End + ' Total', 'Count ' + convert(varchar,[Usercount]),null, null, null,null,null,null,null,
-- sum(isnull([Hours],0)),sum(isnull([BillableHours],0)),sum(isnull([NonBillableHours],0)),sum(isnull([TimeOffHours],0)),sum(isnull([NoCostHours],0)),null,null,null,null,null,null,null,null,null,null,sum(isnull([CostToCompanyTotal],0)),sum(isnull([CostToCompanyTotalPayroll],0)),sum(isnull([GP],0)),sum(isnull([GPPayroll],0)),sum(isnull([Total Rate],0)),
-- CASE WHEN sum(isnull([Total Rate],0)) = 0  THEN 0 ELSE  (sum(isnull([GP],0)) / sum(isnull([Total Rate],0))) *100 END as [GP%],
-- CASE WHEN sum(isnull([Total Rate],0)) = 0  THEN 0 ELSE  (sum(isnull([GPPayroll],0)) / sum(isnull([Total Rate],0))) *100 END as [GP%Payroll],
-- null, null as [Notes],
-- sum(isnull([BillableHours],0)) / CASE WHEN sum(isnull([Hours],0)) <> 0 THEN sum(isnull([Hours],0)) ELSE sum(isnull([BillableHours],1))  END as [Utilisation],
-- sum(isnull([BillableHours],0)) / CASE WHEN sum(isnull([Hours],0)) -sum(isnull([TimeOffHours],0)) <> 0 THEN sum(isnull([Hours],0)) - sum(isnull([TimeOffHours],0)) ELSE sum(isnull([Hours],0)) END   as [UtilisationEx],null,
-- TSR.Rank2, 4 as [Rank1], TSR.[Rank3],null
-- FROM @TSReport TSR
-- LEFT JOIN (SELECT Count(Username) as [Usercount], Rank2 FROM (SELECT distinct UserName, Rank2 FROM @TSReport) A GROUP BY Rank2) TSRC
-- ON TSR.Rank2 = TSRC.Rank2
-- WHERE isnull(TSR.[Hours],0) <> 0
-- AND @GroupBy <> 'Business Unit and Client'
-- GROUP BY TSR.Rank2,[Usercount], TSR.[Rank3]


-- UNION ALL

-- --Grand totals
-- SELECT '<BI>' +  'Grand Total', 'Count ' + convert(varchar,(TSRC.[UserCount])), null,null,null,null,null,null,null,
-- sum(isnull([Hours],0)),sum(isnull([BillableHours],0)),sum(isnull([NonBillableHours],0)),sum(isnull([TimeOffHours],0)),sum(isnull([NoCostHours],0)),null,null,null,null,null,null,null,null,null,null,sum(isnull([CostToCompanyTotal],0)),sum(isnull([CostToCompanyTotalPayroll],0)),sum(isnull([GP],0)),sum(isnull([GPPayroll],0)),sum(isnull([Total Rate],0)),
-- CASE WHEN sum(isnull([Total Rate],0)) = 0  THEN 0 ELSE  (sum(isnull([GP],0)) / sum(isnull([Total Rate],0))) *100 END as [GP%],
-- CASE WHEN sum(isnull([Total Rate],0)) = 0  THEN 0 ELSE  (sum(isnull([GPPayroll],0)) / sum(isnull([Total Rate],0))) *100 END as [GP%Payroll],
-- null, null as [Notes],
-- sum(isnull([BillableHours],0)) / CASE WHEN sum(isnull([Hours],0)) <> 0 THEN sum(isnull([Hours],0)) ELSE sum(isnull([BillableHours],0))  END as [Utilisation],
-- sum(isnull([BillableHours],0)) / CASE WHEN sum(isnull([Hours],0)) -sum(isnull([TimeOffHours],0)) <> 0 THEN sum(isnull([Hours],0)) - sum(isnull([TimeOffHours],0)) ELSE sum(isnull([BillableHours],0))  END as [UtilisationEx],null,
-- 'ZZZZZZZZZZZZZ', 5 as [Rank1], 'ZZZZZZZZZZZZZ' as [Rank3],null
-- FROM @TSReport TSR
-- LEFT JOIN (SELECT Count(Username) as [Usercount] FROM (SELECT distinct UserName FROM @TSReport) A) TSRC
-- ON 1=1
-- WHERE isnull(TSR.[Hours],0) <> 0
-- AND @GroupBy <> 'Business Unit and Client'
-- GROUP BY TSRC.[UserCount]


-- )A


-- ORDER BY Rank3, Rank2,Rank1, [User Name]
--END



SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO