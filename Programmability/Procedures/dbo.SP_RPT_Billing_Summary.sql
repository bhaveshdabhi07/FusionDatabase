SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_RPT_Billing_Summary] (@StartDate DateTime, @EndDate DateTime, @EntityIDArray varchar(8000), @ProjectIDArray varchar(8000), @ProjectStartDate datetime = NULL, @ProjectEndDate datetime = NULL)
AS


--Created by : Hal Fynn
--Created date : 2016/11/22 09:32
--Last modified by : dylan auton
--Last modified : 2021/08/17 17:16
--this SP may be defective as it does not account for billing date ranges which can cause duplicates when rates change

/*
DECLARE @StartDate as DateTime
DECLARE @EndDate as DateTime
DECLARE @EntityIDArray as varchar(8000)
DECLARE @ProjectIDArray as varchar(8000)
SET @StartDate = '2018/08/01'
SET @EndDate = '2018/08/31'
SET @EntityIDArray = '0'
SET @ProjectIDArray = '0'
*/

SET ANSI_WARNINGS OFF
SET NOCOUNT ON

--DECLARE @GroupBy as varchar(50) --Client, Project, Business Unit, User Name, Business Unit and Client
--SET @GroupBy = '{groupby}'


--Temp Table for collecting timesheet data, cost rates, and project rates
DECLARE @Temp TABLE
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
[CostPerHour] decimal(18,2),
[CostPerMonth] decimal(18,2),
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
INSERT INTO @Temp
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
	sum(CASE WHEN  (RCA.ConsultantID) is not null THEN (RCA.[RateAmount]) ELSE CASE WHEN PBT.[BillingTypeID]= 2 THEN [FixedProjectRate] ELSE CASE WHEN isnull(RCR.IsFixedMonthlyRate,0) =1 THEN RCR.[RateAmount] ELSE CASE WHEN isnull(RCR.IsFixedMonthlyRate,0) =0 THEN RCR.[RateAmount] END END END END )  as [Rate],
	ISNULL(RCC.[RateAmount],isnull(CTC.EstHourlyCost * isnull(CTCER.Rate,1),S.CostToCompany)) as [CostPerHour],
	CASE WHEN isnull(IsHourlyContractor,0) = 1  THEN null ELSE CTC.EstMonthlyCost END as [CostPerMonth],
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
LEFT JOIN (SELECT ProjectID,  ProjectNum, ProjectName, EntityID,DivID, projectTypeID, JobDepartmentID, isnull(FixedClientRate,0) as[FixedClientRate], DateStart, DateEnd FROM Projects) P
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
--{where}
WHERE
((@StartDate IS NULL AND @EndDate IS NULL) OR (DA.[Date] BETWEEN @StartDate AND dateadd(day,1,@EndDate)))
AND
(@EntityIDArray = '0' OR  CharIndex( ',' + convert(varchar,DA.EntityID) +',' ,  ',' + @EntityIDArray + ',') > 0)
AND 
(@ProjectIDArray = '0' OR  CharIndex( ',' + convert(varchar,DA.ProjectID) +',' ,  ',' + @EntityIDArray + ',') > 0)
AND ((@ProjectStartDate IS NULL AND @ProjectEndDate IS NULL) OR (CAST(P.DateStart as date) >= CAST(@ProjectStartDate as date) AND CAST(P.DateStart as date) <= CAST(@ProjectEndDate as date))
 OR (CAST(P.DateEnd as date) >= CAST(@ProjectStartDate as date) AND CAST(P.DateEnd as date) <= CAST(@ProjectEndDate as date))) 

GROUP BY Da.TimesheetID, isnull(E.AccountNum, E.EntityID), isnull(E.Company,''),isnull(P.ProjectNum,convert(varchar,P.ProjectID)),isnull(P.ProjectName,''),
isnull(S.StaffNum,S.StaffID),S.Staff,DA.OverrideRate,  M.ModuleName, LBusUnit.Value,LineStatusID,RCC.[RateAmount],CTCER.Rate,CTC.EstHourlyCost,
S.CostToCompany,DA.BillingStatusID, WT.Value, LSBusUnit.Value,P.EntityID,P.ProjectID,DA.ForUserID,CTC.IsHourlyContractor,CTC.EstMonthlyCost,DA.Date, S.IsPermanent


--Temp table for calculating the percentage of each month visible in this report
DECLARE @MonthCounter as datetime
DECLARE @MonthEnd as datetime
DECLARE @MonthRatio TABLE
(
[MonthDate] datetime
)
SET @MonthCounter = (SELECT min(TSDate) FROM @Temp)
WHILE @MonthCounter <  (SELECT max(TSDate) FROM @Temp)
BEGIN
INSERT INTO @MonthRatio
SELECT @MonthCounter
SET @MonthCounter = dateadd(month,1,@MonthEnd)
END

--Temp table for calculating total hours for each user per month (only used for fixed client rate billing - type 6)
DECLARE @TotalHours as  table
([UserID] int,
[EntityID] int,
[ProjectID] int,
[TotalHours] decimal(18,2),
[TotalSplitClientBillableHours] decimal(18,2),
[TSMonth] int,
[TSYear] int,
[Rate] decimal(18,2)
)

INSERT INTO @TotalHours
SELECT ForuserID,DA.Entityid, DA.ProjectID, sum(isnull(hoursdone,0)) as [TotalHours],
sum(CASE WHEN  BillingStatusID = 0  AND RA.ProjectID is not null  AND isnull(WT.Value,'') not like '%No Cost%' AND isnull(WT.Value,'') not like '%Leave%' AND isnull(WT.Value,'') NOT like '%Holiday%'  THEN (isnull(hoursdone,0)) ELSE 0 END) as [TotalSplitClientBillableHours],
TSMonth, TSYear, RA.RateAmount
FROM
(
--Timesheets not yet authorised
SELECT ForUserID,ProjectID, T.HoursDone, year(DA.[Date]) as [TSYear], month(DA.[Date]) as [TSMonth], DA.ModuleID, isnull(T.NeedInvoice,0) as [BillingStatusID], DA.Date, Entityid
FROM DevAppointment DA
LEFT JOIN (SELECT TimesheetID, DevApptID,HoursDone, NeedInvoice FROM Timesheet) T
ON DA.DevApptID = T.DevApptID
WHERE isnull(T.TimesheetID,0) NOT in (SELECT TimesheetID FROM TimesheetBilling)

UNION ALL

--Timesheets already authorised
SELECT UserID, ProjectID, TotalHours , year(Timesheetdate) as [TSYear], month(Timesheetdate) as [TSMonth], ModuleID,BillingStatusID, TimesheetDate ,EntityID
FROM TimesheetBilling
) DA
LEFT JOIN @MonthRatio MR
ON DA.TSMonth = month(MR.MonthDate) AND DA.TSYear = Year(MR.MonthDate)
LEFT JOIN (SELECT ModuleID, ModuleName,TimesheetReportCatID,[Status] FROM Modules) M
ON DA.ModuleID = M.ModuleID
LEFT JOIN (SELECT * FROM Lookup) WT
ON M.TimesheetReportCatID = WT.Lookupid
LEFT JOIN (SELECT distinct projectid FROM ProjectBilling where billingtypeid = 7 /* 7 = internal type, so ignore*/) PBT
ON DA.ProjectID = PBT.ProjectID
LEFT JOIN (Select userID, StaffID FROM Users) U
ON DA.ForUserId = U.UserID
LEFT JOIN  (SELECT distinct   ProjectID ,ConsultantID, ValidFrom, ValidTo,RateAmount  FROM RateCardAmount where IsFixedClientRate =1  ) RA
ON  DA.ProjectID = RA.ProjectID AND U.StaffID  = RA.ConsultantID  AND DA.Date  BETWEEN RA.ValidFrom and RA.ValidTo
WHERE  isnull(WT.Value,'') not like '%No Cost%' AND isnull(WT.Value,'') not like '%Leave%' AND isnull(WT.Value,'') NOT like '%Holiday%'
AND PBT.ProjectID is null
AND RA.Projectid is not null
AND DA.BillingStatusID <> 4
GROUP BY ForUserID, TSMonth, TSYear, DA.EntityID, DA.ProjectID, RA.RateAmount


UPDATE @TotalHours
SET [TotalSplitClientBillableHours] = TT.[TotalSplitClientBillableHours]
FROM @TotalHours T
LEFT JOIN (SELECT EntityID, TSMonth, TSYear, Rate, sum(isnull([TotalSplitClientBillableHours],0)) as [TotalSplitClientBillableHours]  FROM @TotalHours  GROUP BY   TSMonth, TSYear, Rate, Entityid ) TT
ON T.Rate = TT.Rate
AND T.TSMonth = TT.TSMonth
AND T.TSYear = TT.TSYear
--DYLAN 20180807 added this join to fix fixed billing amounts
AND T.EntityID = TT.EntityID



--Temp table for calculating total hours for each user per month (only used for calculating monthly costs)
DECLARE @TotalHoursPerUser as  table
([UserID] int,
[TotalHours] decimal(18,2),
[TSMonth] int,
[TSYear] int
)

INSERT INTO @TotalHoursPerUser
SELECT ForuserID, sum(isnull(hoursdone,0)) as [TotalHours],
TSMonth, TSYear
FROM
(
--Timesheets not yet authorised
SELECT ForUserID,ProjectID, T.HoursDone, year(DA.[Date]) as [TSYear], month(DA.[Date]) as [TSMonth], DA.ModuleID, isnull(T.NeedInvoice,0) as [BillingStatusID], DA.Date, Entityid
FROM DevAppointment DA
LEFT JOIN (SELECT TimesheetID, DevApptID,HoursDone, NeedInvoice FROM Timesheet) T
ON DA.DevApptID = T.DevApptID
WHERE isnull(T.TimesheetID,0) NOT in (SELECT TimesheetID FROM TimesheetBilling)

UNION ALL

--Timesheets already authorised
SELECT UserID, ProjectID, TotalHours , year(Timesheetdate) as [TSYear], month(Timesheetdate) as [TSMonth], ModuleID,BillingStatusID, TimesheetDate ,EntityID
FROM TimesheetBilling
) DA
LEFT JOIN (SELECT ModuleID, ModuleName,TimesheetReportCatID,[Status] FROM Modules) M
ON DA.ModuleID = M.ModuleID
LEFT JOIN (SELECT * FROM Lookup) WT
ON M.TimesheetReportCatID = WT.Lookupid
LEFT JOIN (Select userID, StaffID FROM Users) U
ON DA.ForUserId = U.UserID
WHERE  isnull(WT.Value,'') not like '%No Cost%' AND isnull(WT.Value,'') not like '%Leave%' AND isnull(WT.Value,'') NOT like '%Holiday%' and BillingStatusID <> 4
GROUP BY ForUserID, TSMonth, TSYear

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
[IsPermanent] bit
)




--Details (Rank 3)
INSERT INTO @TSReport ([UserName], [StaffNum], [StaffBusinessUnit], [ProjectBusinessUnit], [Module] , [Hours], [TotalBillableEntityHrs],[BillingType], [CostPerHour] ,[CalcCostPerHour],[CapturedCost], [CostToCompanyTotal], [Rate], [CapturedRate], Rank3,Rank2,Rank1,
[BillableHours],[NonBillableHours], TimeOffHours, [NoCostHours], EntityID, BillingTypeID,[ProjectID],UserID, Currency, ROE, [IsDuplicate],[IsPermanent] )
SELECT
Staff as [Description],
[Staff No],
[StaffBusinessUnit],[BusinessUnit] , null /*Module*/ as [Module],
sum([Hours]),
isnull(THBH.[TotalSplitClientBillableHours],0),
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
--CASE WHEN T.CostPerMonth is null THEN [CostPerHour] ELSE (T.CostPerMonth ) /TH.TotalHours END as [CalcCostPerHour] ,
0 as [CalcCostPerHour],
isnull(T.CostPerMonth,T.[CostPerHour]) as [CapturedCost],
CASE WHEN T.CostPerMonth is not null
THEN
sum(isnull([Hours],0) - isnull([NoCostHours],0)) * (T.CostPerMonth  /TH.TotalHours )
ELSE
sum(isnull([Hours],0)- isnull([NoCostHours],0)) *  [CostPerHour]
END as [TotalCost],
--sum(isnull([Hours],0)) * (CASE WHEN T.CostPerMonth is null THEN [CostPerHour] ELSE (T.CostPerMonth ) /TH.TotalHours END) as [TotalCost],
isnull(T.[Rate],0),
ISNULL(T.[Rate],0),
/*CASE
      WHEN @GroupBy = 'Business Unit' THEN StaffBusinessUnit
      WHEN @GroupBy = 'Business Unit and Client' THEN  isnull(StaffBusinessUnit,'Unknown') + '#' +  Company + '#' + Project
      WHEN @GroupBy = 'Client' THEN Company
      WHEN @GroupBy = 'Project' THEN Company
      WHEN @GroupBy = 'User Name' THEN Staff
END*/ null as [Rank3],
/*CASE
      WHEN @GroupBy = 'Business Unit' THEN StaffBusinessUnit
      WHEN @GroupBy = 'Business Unit and Client' THEN StaffBusinessUnit
      WHEN @GroupBy = 'Client' THEN Company
      WHEN @GroupBy = 'Project' THEN Project
      WHEN @GroupBy = 'User Name' THEN Staff
END*/ null as [Rank2],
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
FROM @Temp T
LEFT JOIN (SELECT EntityID, Currency FROM Entity) E
      ON T.EntityID = E.EntityID
LEFT JOIN (SELECT ExchangeRateID, Currency, Rate As [ROE], IsDefault FROM ExchangeRates) ER
      ON (E.Currency = ER.ExchangeRateID) OR (isnull(E.Currency,0) = 0 AND ER.IsDefault =1)
LEFT JOIN (SELECT [UserID], sum(isnull([TotalHours],0)) as [TotalHours],[TSMonth],[TSYear] FROM @TotalHoursPerUser  where TotalHours <>0 GROUP BY UserID, TSYear, TSMonth HAVING sum(isnull([TotalHours],0)) <> 0) TH
ON T.UserID = TH.UserID and year(T.TSDate) = TH.TSYear and month(T.TSDate) = TH.TSMonth
LEFT JOIN (SELECT EntityID,ProjectID, UserID,  [TotalSplitClientBillableHours],[TSMonth],[TSYear], Rate FROM @TotalHours) THBH
ON T.EntityID = THBH.EntityID
AND year(T.TSDate) = THBH.TSYear
AND month(T.TSDate) = THBH.TSMonth  
AND T.Rate = THBH.Rate
AND THBH.ProjectID = T.ProjectId
AND T.UserID = THBH.UserID  
Group By  [CostPerHour],T.CostPerMonth ,T.[Rate],Staff, [Staff No], /*Module,*/ Company,[Project No],Project, BusinessUnit,BillingTypeID,/*IsFixedMonthlyRate,*/[StaffBusinessUnit], T.[EntityID], BillingTypeID,T.[ProjectID], T.UserID, ER.Currency, ER.ROE , T.IsPermanent,
TH.TotalHours,THBH.[TotalSplitClientBillableHours]




--11: Billing based on user weekly rate
UPDATE @TSReport SET 
[Total Rate] = 
CASE WHEN isnull(TTB.[TotalBillableHours],0) = 0 
	THEN
		0
	ELSE
		T.[Rate] / TTB.[TotalBillableHours]
	END
FROM @TSReport T
LEFT JOIN (   SELECT UserID, ProjectID, Rate, sum( BillableHours) as [TotalBillableHours], year([Date]) as [TSYear], DATEPART(ww,[Date]) as [TSWeek] 
                      FROM @TSReport  WHERE BillingTypeID = 1
                      GROUP BY UserID, ProjectID, Rate, year([Date]), DATEPART(ww,[Date])) TTB
       ON T.USerID = TTB.UserID AND T.ProjectID = TTB.ProjectID AND T.Rate = TTB.Rate 
              AND Year(T.[Date]) = TTB.TSYear  
			  AND DATEPART(ww,T.[Date]) = TTB.TSWeek
WHERE BillingTypeID = 11

--10: Billing based on user daily rate
UPDATE @TSReport SET 
[Total Rate] = 
CASE WHEN isnull(TTB.[TotalBillableHours],0) = 0 
	THEN
		0
	ELSE
		T.[Rate] / TTB.[TotalBillableHours]
	END
FROM @TSReport T
LEFT JOIN (   SELECT UserID, ProjectID, Rate, sum( BillableHours) as [TotalBillableHours], year([Date]) as [TSYear], DATEPART(ww,[Date]) as [TSWeek] , DAY([Date]) as [TSDay]
                      FROM @TSReport  WHERE BillingTypeID = 1
                      GROUP BY UserID, ProjectID, Rate, year([Date]), DATEPART(ww,[Date]), DAY([Date])) TTB
       ON T.USerID = TTB.UserID AND T.ProjectID = TTB.ProjectID AND T.Rate = TTB.Rate 
              AND Year(T.[Date]) = TTB.TSYear  
			  AND DATEPART(ww,T.[Date]) = TTB.TSWeek 
			  AND DAY(T.[Date]) = TTB.TSDay
WHERE BillingTypeID = 10


--Billing based on cost to company + value
UPDATE @TSReport SET
[Total Rate]  = [BillableHours] * ( T.[Rate] + T.CostPerHour),
[Rate] =   T.[Rate] + T.CostPerHour,
[CapturedRate] = T.[Rate] + T.CostPerHour
FROM @TSReport T
WHERE BillingTypeID = 9

--Billing based on cost to company + markup %
UPDATE @TSReport SET
[Total Rate]  = [BillableHours] * round( (isnull(T.[Rate],0) / 100 + 1) * T.CostPerHour,2),
[Rate] =  round( (isnull(T.[Rate],0) / 100 + 1) * T.CostPerHour,2),
[CapturedRate] = round( (isnull(T.[Rate],0) / 100 + 1) * T.CostPerHour,2)
FROM @TSReport T
WHERE BillingTypeID = 8

--internal project, so no value
UPDATE @TSReport SET
[Total Rate] = 0,
[Rate] = 0,
[CostToCompanyTotal]  = 0,
[CostPerHour]  = 0,
[CapturedCost] = 0,
[CalcCostPerHour] = 0
FROM @TSReport T
WHERE BillingTypeID = 7


--split billing across all selected projects for all selected users for client
UPDATE @TSReport SET
[Total Rate] =  ([BillableHours] /  CASE WHEN T.TotalBillableEntityHrs  = 0 THEN  1 ELSE  T.TotalBillableEntityHrs END ) * T.[Rate],
[Rate] = ( T.[CapturedRate]  /  CASE WHEN T.TotalBillableEntityHrs = 0 THEN  1 ELSE  T.TotalBillableEntityHrs END )
FROM @TSReport T
WHERE BillingTypeID = 6


--split billing across single project
UPDATE @TSReport SET
[Total Rate]  = ([BillableHours] /  CASE WHEN TH.[TotalBillableHrs] = 0 THEN  1 ELSE  TH.[TotalBillableHrs] END ) * T.[Rate],
[Rate] = ( T.[Rate]  /  CASE WHEN TH.[TotalBillableHrs] = 0 THEN  1 ELSE  TH.[TotalBillableHrs] END )
FROM @TSReport T
LEFT JOIN (SELECT ProjectID,isnull(Rate,0) as [Rate], sum(isnull([BillableHours],0)) as [TotalBillableHrs] FROM  @TSReport WHERE BillingTypeID = 2 GROUP BY ProjectID,isnull(Rate,0)) TH
ON T.ProjectID = TH.ProjectID
WHERE BillingTypeID = 2

--Billing based on user hourly rate
UPDATE @TSReport SET
[Total Rate]  = isnull([BillableHours],0)  * [Rate]
WHERE BillingTypeID =0


--Billing based on user monthly rate
UPDATE @TSReport SET
[Total Rate]  = ([BillableHours] /  CASE WHEN TH.[TotalBillableHrs] = 0 THEN  1 ELSE  TH.[TotalBillableHrs] END ) * T.[Rate],
[Rate] = ( T.[Rate]  /  CASE WHEN TH.[TotalBillableHrs] = 0 THEN  1 ELSE  TH.[TotalBillableHrs] END )
FROM @TSReport T
LEFT JOIN (SELECT ProjectID,[UserID], max(isnull(Rate,0)) as [Rate], sum(isnull([BillableHours],0)) as [TotalBillableHrs] FROM  @TSReport WHERE BillingTypeID = 1 GROUP BY ProjectID,[UserID]) TH
ON T.ProjectID = TH.ProjectID  AND T.[UserID] = TH.[UserID]
WHERE BillingTypeID = 1


UPDATE @TSReport
SET [Rate] = [Rate] * isnull(ROE,1),
[Total Rate]  = [Total Rate] * ROE,
[CalcCostPerHour] = [CostToCompanyTotal] * CASE WHEN ([Hours] - [NoCostHours])  <> 0 THEN 1 / ([Hours] -[NoCostHours]) ELSE 0 END

UPDATE @TSReport
SET GP =  CASE WHEN isnull([Total Rate],0) > 0 THEN isnull([Total Rate],0) - isnull(CostToCompanyTotal,0) ELSE 0 END ,
GPPercent = CASE WHEN isnull([Total Rate],0) > 0 AND   isnull(CostToCompanyTotal,0) > 0 THEN ((isnull([Total Rate],0) - isnull(CostToCompanyTotal,0)) /  isnull([Total Rate],0)) * 100 ELSE 0 END



--Final Report

SELECT E.Company as [ClientName], P.ProjectName as [ProjectName], CONVERT(varchar,P.DateStart,111) + ' - ' + CONVERT(varchar,P.DateEnd,111) as [ProjectDates], Currency,
convert(money,sum(isnull([CostToCompanyTotal],0)),1) as [TotalCost],
convert(money,sum(isnull([Total Rate],0)),1) as [TotalBilling],
convert(money,sum(isnull([GP],0)),1) as [GP],
convert(money,(CASE WHEN  sum(isnull([CostToCompanyTotal],0))  <> 0 THEN sum(isnull([Total Rate],0)) /  sum(isnull([CostToCompanyTotal],0)) ELSE 1 END - 1) *100) as [GPPer],
convert(money,sum(CASE WHEN isnull([Total Rate],0) <> 0 THEN GP / [Total Rate] ELSE 0 END * 100) ,1)  as [MarginPer]
FROM @TSReport TS
LEFT JOIN (SELECT EntityID, Company, AccountNum FROM Entity) E
ON TS.EntityID = E.EntityID
LEFT JOIN (SELECT ProjectID, ProjectNum, ProjectName, DivID,DateStart,DateEnd FROM Projects) P
ON TS.ProjectID = P.ProjectID
LEFT JOIN Lookup LD
ON P.DivId = LD.Lookupid
LEFT JOIN (SELECT max(NoteID) as [NoteID], EntityID, ProjectID FROM Notes N LEFT JOIN Lookup LNT ON N.NoteTypeID = LNT.LookupID WHERE LNT.Value like '%billing%' group by EntityID, ProjectID ) NM
ON TS.EntityID = NM.EntityID AND TS.ProjectID = NM.ProjectID
LEFT JOIN (SELECT NoteID, isnull([Description], [Subject]) as [Note] FROM Notes) N
ON NM.NoteID = N.NoteID
WHERE isnull(TS.[Hours],0) <> 0
GROUP BY E.Company, P.ProjectName,TS.Currency, P.DateStart, P.DateEnd
ORDER BY Company, P.ProjectName


SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO