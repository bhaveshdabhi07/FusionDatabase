SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Resource_Summary] (@StartDate DateTime, @EndDate DateTime, @ProjectIDs varchar(MAX),@EntityIDs varchar(MAX),@BusinessUnitIDs varchar(MAX), @ProjectStateID int)
AS

--Created by	:	Hal Fynn
--Created date	:	2016/11/20 18:52
--Last modified	:	2016/11/20 18:52



SET ANSI_WARNINGS OFF
SET NOCOUNT ON

/*
DECLARE @StartDate as DateTime
DECLARE @EndDate as DateTime
DECLARE @ProjectID as Int
SET @StartDate = '2016/01/01'
SET @EndDate = '2017/01/01 23:59:59'
SET @ProjectID = 8161
*/

--Create Temp Table
DECLARE @Temp TABLE
(
[Acc No] varchar(50),
[Company] varchar(1000),
[Project No] varchar(50),
[Project] varchar(500),
[Module] varchar(500),
[Staff No] varchar(50),
[Staff] varchar(1000),
[Hours] decimal(18,2),
[Rate] decimal(18,2),
[Cost To Company] decimal(18,2),
[BusinessUnit] varchar(1000),
[BillableHours] decimal(18,2),
[NonBillableHours] decimal(18,2),
[TimeOffHours] decimal(18,2),
[BillingTypeID] int,
[StaffBusinessUnit] varchar(1000),
[EntityID] int,
[ProjectID] int,
[UserID] int
)

--Populate Temp Table
INSERT INTO @Temp
SELECT 
isnull(E.AccountNum, E.EntityID), 
isnull(E.Company,''),
isnull(P.ProjectNum,convert(varchar,P.ProjectID)),
isnull(P.ProjectName,''),
isnull(M.ModuleName,''),
isnull(S.StaffNum,S.StaffID),
S.Staff,
sum(CASE WHEN isnull(WT.Value,'') NOT like '%Holiday%' THEN DateDiff(n, DA.[Date], DA.EndDate) /60.00 ELSE 0 END ) as [Hours],
 CASE WHEN  max(RCA.ConsultantID) is not null THEN max(RCA.[RateAmount]) ELSE CASE WHEN [BillingTypeID]= 2 THEN [FixedProjectRate] ELSE CASE WHEN isnull(RCR.IsFixedMonthlyRate,0) =1 THEN RCR.[RateAmount] ELSE CASE WHEN isnull(RCR.IsFixedMonthlyRate,0) =0 THEN RCR.[RateAmount] END END END END   as [Rate],
ISNULL(RCC.[RateAmount],isnull(CTC.EstHourlyCost,0)) as [CostToCompany],
ISNULL(LBusUnit.Value, '') AS [BusinessUnit],
CASE WHEN BillingStatusID = 0  AND isnull(WT.Value,'') not like '%Leave%' AND isnull(WT.Value,'') NOT like '%Holiday%' THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [BillableHours],
CASE WHEN BillingStatusID <> 0 AND isnull(WT.Value,'') not like '%Leave%' AND isnull(WT.Value,'') NOT like '%Holiday%' THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [NonBillableHours],
CASE WHEN isnull(WT.Value,'') like '%Leave%' THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [TimeOffHours],
CASE WHEN [BillingTypeID] = 7 THEN 7 ELSE CASE WHEN  max(RCA.ConsultantID) is not null THEN 6 ELSE CASE WHEN [BillingTypeID]= 2 THEN 2 ELSE CASE WHEN isnull(RCR.IsFixedMonthlyRate,0) =1 THEN 1 ELSE CASE WHEN isnull(RCR.IsFixedMonthlyRate,0) =0 THEN  0 END END END END END as [BillingTypeID],
-- 0=hourly rate per user, 1=fixed rate per user (regardless of hours), 2=fixed rate per project, 3=Milestone based, 4=Adhoc, 5=SLA, 6=Fixed Client Rate, 7=Internal
LSBusUnit.Value as [StaffBusinessUnit],
P.EntityID, P.[ProjectID], DA.[ForUserID]
FROM
	(	
		--Timesheets already authorised
		SELECT UserID as [ForuserID], ProjectID, ModuleID, null as [DevapptStatus], Timesheetdate as [Date], dateadd(n,TotalHours * 60.00 ,Timesheetdate) as [EndDate],EntityID, Notes, [Subject], ClientRef , overriderate,isnull(BillingStatusID,0) as [BillingstatusID],isnull(LineStatusID,1) as [LineStatusId]
		FROM TimesheetBilling
		WHERE Timesheetdate Between @StartDate AND @EndDate
	) DA
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
	ON DA.ForUserID = U.UserID
LEFT JOIN (SELECT StaffID, CASE WHEN isnull(Nickname,'') = '' THEN Firstname ELSE NickName END + ' ' + isnull(surname,'') as [Staff], StaffNum, JobDepartment, IsPermanent, DoNotShowOnBillingReport FROM Staff) S
	ON U.StaffID = S.StaffID 
LEFT JOIN (SELECT * FROM StaffCost) CTC
	ON S.StaffID = CTC.StaffID AND DA.[Date] between CTC.ValidFrom AND CTC.ValidTo
LEFT JOIN (SELECT SL.StaffID, SL.CurrentDeptID, SL.EffectiveDate as [FromDate], isnull(min(SLi.EffectiveDate),'9999/12/31' )  as [ToDate]
			FROM Staff_Log SL
			LEFT JOIN (SELECT * FROM Staff_Log) SLi
			ON SL.StaffID = SLi.StaffID AND Sli.EffectiveDate > SL.EffectiveDate
			GROUP BY SL.StaffID, SL.CurrentDeptID, SL.EffectiveDate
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
LEFT JOIN (SELECT ProjectID, ModuleID, ConsultantID, RateAmount as [RateAmount], IsFixedMonthlyRate, ValidFrom, ValidTo FROM RateCardAmount WHERE isnull(IsCostToCompany,0) = 0 AND isnull(RateAmount,0) > 0 ) RCR
	ON (DA.ProjectID = RCR.ProjectID ) AND DA.ModuleID = RCR.ModuleID AND S.StaffID = RCR.ConsultantID AND DA.[Date] BETWEEN  RCR.ValidFrom AND RCR.ValidTo
LEFT JOIN (SELECT ProjectID, ModuleID, ConsultantID, RateAmount as [RateAmount], ValidFrom, ValidTo FROM RateCardAmount WHERE isnull(IsCostToCompany,0) = 1 ) RCC
	ON (DA.ProjectID = RCC.ProjectID OR RCC.ProjectID = 0 ) AND (DA.ModuleID = RCC.ModuleID  OR RCC.ModuleID =0) AND S.StaffID = RCC.ConsultantID AND DA.[Date] BETWEEN  RCC.ValidFrom AND RCC.ValidTo
LEFT JOIN Lookup LBusUnit 
	ON LBusUnit.LookupID = P.JobDepartmentID
LEFT JOIN Lookup LSBusUnit 
	ON LSBusUnit.LookupID = isnull(SL.CurrentDeptID, S.JobDepartment)
LEFT JOIN (SELECT ProjectID, max(BillingTypeID) as [BillingTypeID] FROM ProjectBilling WHERE BillingTypeID <> 6 GROUP BY ProjectID) PBT
	ON P.ProjectID = PBT.ProjectID
LEFT JOIN (SELECT distinct ConsultantID, ProjectID, ValidFrom, ValidTo,RateAmount FROM RateCardAmount WHERE IsFixedClientRate = 1  ) RCA
	ON S.StaffID = RCA.ConsultantID AND P.ProjectID = RCA.ProjectID AND DA.Date Between RCA.ValidFrom AND RCA.ValidTo
GROUP BY isnull(E.AccountNum, E.EntityID), isnull(E.Company,''),isnull(P.ProjectNum,convert(varchar,P.ProjectID)),isnull(P.ProjectName,''),
isnull(S.StaffNum,S.StaffID),S.Staff,DA.OverrideRate, RCR.RateAmount,ISNULL(RCC.[RateAmount],isnull(CTC.EstHourlyCost,0)), M.ModuleName, LBusUnit.Value,BillingStatusID,LineStatusID,
isnull(IsFixedMonthlyRate,0),LSBusUnit.Value , PBT.[BillingTypeID], RCR.IsFixedMonthlyRate,  PFB.FixedProjectRate, P.Entityid, P.[ProjectID], DA.[ForUserID], WT.Value,isnull(M.ModuleName,'')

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
[BillingTypeID] int,
[BillingType] varchar(1000) collate database_default,
[CostToCompany] decimal(18,2),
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
[GP] decimal(18,2),
[GPPercent] decimal(18,2),
[EntityID] int,
[ProjectID] int,
[UserID] int,
[Currency] varchar(50) collate database_default,
[ROE] float
)


--Details 
INSERT INTO @TSReport ([UserName], [StaffNum], [StaffBusinessUnit], [ProjectBusinessUnit], [Module] , [Hours],[BillingType], [CostToCompany],[CostToCompanyTotal], [Rate], [CapturedRate], Rank3,Rank2,Rank1,
[BillableHours],[NonBillableHours], TimeOffHours,EntityID, BillingTypeID,[ProjectID],UserID, Currency, ROE)
SELECT 
Staff as [Description], 
[Staff No],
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
END as [Billing Type],
[Cost To Company],
sum(isnull([Hours],0)) * [Cost To Company],
isnull([Rate],0),
ISNULL([Rate],0),
Staff as [Rank3],
Staff as [Rank2],
3 as [Rank1],
sum([BillableHours]) as [BillableHours],
sum([NonBillableHours]) as [NonBillableHours] ,
sum([TimeOffHours]) as [TimeOffHours] ,
T.EntityID, BillingTypeID,[ProjectID],UserID,
ER.Currency,
ER.ROE
FROM @Temp T
LEFT JOIN (SELECT EntityID, Currency FROM Entity) E
	ON T.EntityID = E.EntityID
LEFT JOIN (SELECT ExchangeRateID, Currency, Rate As [ROE], IsDefault FROM ExchangeRates) ER
	ON (E.Currency = ER.ExchangeRateID) OR (isnull(E.Currency,0) = 0 AND ER.IsDefault =1)
Group By  [Cost To Company],[Rate],Staff, [Staff No], /*Module,*/ Company,[Project No],Project, BusinessUnit,BillingTypeID,/*IsFixedMonthlyRate,*/[StaffBusinessUnit], T.[EntityID], BillingTypeID,[ProjectID], UserID, ER.Currency, ER.ROE


--internal project, so no value
UPDATE @TSReport SET 
[Total Rate] = 0,
[Rate] = 0,
[CostToCompany] = 0,
[CostToCompanyTotal] = 0
FROM @TSReport T
LEFT JOIN (SELECT EntityID,isnull(Rate,0) as [Rate], sum(isnull([BillableHours],0)) as [TotalBillableHrs] FROM  @TSReport WHERE BillingTypeID = 6 GROUP BY EntityID,isnull(Rate,0)) TH
ON T.EntityID = TH.EntityID AND isnull(T.Rate,0) = TH.Rate 
WHERE BillingTypeID = 7


--split billing across all selected projects for all selected users for client
UPDATE @TSReport SET 
[Total Rate] = ([BillableHours] /  CASE WHEN TH.[TotalBillableHrs] = 0 THEN  1 ELSE  TH.[TotalBillableHrs] END ) * T.[Rate] * (DateDiff(month, @startdate, @enddate))
--,[Rate] = ( (T.[Rate] * (DateDiff(month, @startdate, @enddate))) /  CASE WHEN TH.[TotalBillableHrs] = 0 THEN  1 ELSE  TH.[TotalBillableHrs] END ) 
FROM @TSReport T
LEFT JOIN (SELECT EntityID,isnull(Rate,0) as [Rate], sum(isnull([BillableHours],0)) as [TotalBillableHrs] FROM  @TSReport WHERE BillingTypeID = 6 GROUP BY EntityID,isnull(Rate,0)  ) TH
ON T.EntityID = TH.EntityID AND isnull(T.Rate,0) = TH.Rate 
WHERE BillingTypeID = 6


--split billing across single project
UPDATE @TSReport SET 
[Total Rate]  = ([BillableHours] /  CASE WHEN TH.[TotalBillableHrs] = 0 THEN  1 ELSE  TH.[TotalBillableHrs] END ) * T.[Rate] *(DateDiff(month, @startdate, @enddate))
--,[Rate] = (( T.[Rate] * (DateDiff(month, @startdate, @enddate)))  /  CASE WHEN TH.[TotalBillableHrs] = 0 THEN  1 ELSE  TH.[TotalBillableHrs] END ) 
FROM @TSReport T
LEFT JOIN (SELECT ProjectID,isnull(Rate,0)  as [Rate], sum(isnull([BillableHours],0)) as [TotalBillableHrs] FROM  @TSReport WHERE BillingTypeID = 2 GROUP BY ProjectID,isnull(Rate,0)) TH
ON T.ProjectID = TH.ProjectID 
WHERE BillingTypeID = 2



--Billing based on user hourly rate
UPDATE @TSReport SET 
[Total Rate]  = isnull([BillableHours],0)  * [Rate]
WHERE BillingTypeID =0


--Billing based on user monthly rate
UPDATE @TSReport SET 
[Total Rate]  = ([BillableHours] /  CASE WHEN TH.[TotalBillableHrs] = 0 THEN  1 ELSE  TH.[TotalBillableHrs] END ) * T.[Rate] *(DateDiff(month, @startdate, @enddate)),
[Rate] = ( (T.[Rate] *(DateDiff(month, @startdate, @enddate)) ) /  CASE WHEN TH.[TotalBillableHrs] = 0 THEN  1 ELSE  TH.[TotalBillableHrs] END ) 
FROM @TSReport T
LEFT JOIN (SELECT ProjectID,[UserID], max(isnull(Rate,0)) as [Rate], sum(isnull([BillableHours],0)) as [TotalBillableHrs] FROM  @TSReport WHERE BillingTypeID = 1 GROUP BY ProjectID,[UserID]) TH
ON T.ProjectID = TH.ProjectID  AND T.[UserID] = TH.[UserID]
WHERE BillingTypeID = 1


UPDATE @TSReport
SET [Rate] = [Rate] * isnull(ROE,1),
[Total Rate]  = [Total Rate] * ROE

UPDATE @TSReport
SET GP = isnull([Total Rate],0) - isnull(CostToCompanyTotal,0) ,
GPPercent = CASE WHEN isnull([Total Rate],0) > 0 AND   isnull(CostToCompanyTotal,0) > 0 THEN ((isnull([Total Rate],0) - isnull(CostToCompanyTotal,0)) /  isnull([Total Rate],0)) * 100 ELSE 0 END


--Details
SELECT [UserName],E.Company,ProjectName,BillingType,
CASE WHEN isnull(BillingTypeId,0) = 0 THEN TS.[Rate] ELSE 0 END as [TimeAndMaterialBillingRate],
CASE WHEN isnull(BillingTypeId,0) = 0 THEN BillableHours ELSE 0 END as [TMBillableHrs],
CASE WHEN isnull(BillingTypeId,0) = 0 THEN NonBillableHours ELSE 0 END as [TMNonBillableHrs],
CASE WHEN isnull(BillingTypeId,0) <> 0 THEN TS.[Rate] ELSE 0 END as [FixedBillingRate],
CASE WHEN isnull(BillingTypeId,0) <> 0 THEN BillableHours ELSE 0 END as [FixedBillableHrs],
CASE WHEN isnull(BillingTypeId,0) <> 0 THEN NonBillableHours ELSE 0 END as [FixedNonBillableHrs],
TimeOffHours,
[Hours] as [TotalHrs],
TS.[Total Rate] as [BillingTotal],
CostToCompanyTotal,
isnull(TS.[Total Rate],0) - isnull(CostToCompanyTotal,0) as [Profit],
round(CASE WHEN isnull(TS.[Total Rate],0) <> 0 THEN (isnull(TS.[Total Rate],0) - isnull(CostToCompanyTotal,0)) / isnull(TS.[Total Rate],0) ELSE 0 END * 100,2) as [Margin]
FROM @TSReport TS
LEFT JOIN (SELECT EntityID, Company, AccountNum,BusCatID FROM Entity) E
	ON TS.EntityID = E.EntityID
LEFT JOIN (SELECT ProjectID, ProjectNum, ProjectName, DivID,ProjectStateID,JobDepartmentID FROM Projects) P
	ON TS.ProjectID = P.ProjectID
LEFT JOIN Lookup LD
	ON P.DivId = LD.Lookupid
LEFT JOIN (SELECT max(NoteID) as [NoteID], EntityID, ProjectID FROM Notes N LEFT JOIN Lookup LNT ON N.NoteTypeID = LNT.LookupID WHERE LNT.Value like '%billing%' group by EntityID, ProjectID ) NM
	ON TS.EntityID = NM.EntityID AND TS.ProjectID = NM.ProjectID
LEFT JOIN (SELECT NoteID, isnull([Description], [Subject]) as [Note] FROM Notes) N
	ON NM.NoteID = N.NoteID
--WHERE @ProjectId = 0 OR TS.ProjectID = @ProjectId
 WHERE (@ProjectIds = '0' OR  charindex( ',' + (convert(varchar, TS.ProjectID) + ','), ',' + @ProjectIds + ',',0) > 0)
 AND (@EntityIDs = '0' OR  charindex( ',' + (convert(varchar, E.EntityID) + ','), ',' + @EntityIDs + ',',0) > 0)
 AND (@BusinessUnitIDs = '0' OR  charindex( ',' + (convert(varchar, P.JobDepartmentID) + ','), ',' + @BusinessUnitIDs + ',',0) > 0)
AND (isnull(P.ProjectStateID,0) = isnull(@ProjectStateID,0) OR isnull(@ProjectStateID,0) = 0 )


SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO