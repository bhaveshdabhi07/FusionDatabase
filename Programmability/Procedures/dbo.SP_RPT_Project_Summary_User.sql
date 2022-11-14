SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_RPT_Project_Summary_User] (@StartDate DateTime, @EndDate DateTime, @ProjectID int)
AS

--Created by		:	Hal Fynn
--Created date		:	2016/11/20 18:52
--Last modified by	:	Hal Fynn
--Last modified		:	2018/11/06 15:34


SET ANSI_WARNINGS OFF
SET NOCOUNT ON




DECLARE @LocalStartDate as DateTime
DECLARE @LocalEndDate as DateTime
DECLARE @LocalProjectID as Int
SET @LocalStartDate = @StartDate
SET @LocalEndDate = @EndDate
SET @LocalProjectID = @ProjectID



--Ensure website-passed date is correct:
SET @LocalEndDate = dateadd(day,1,convert(varchar,@LocalEndDate,111))

--Create Temp Table
DECLARE @Temp TABLE
(
[TSDate] Datetime,
[Acc No] varchar(50),
[Company] varchar(1000),
[Project No] varchar(50),
[Project] varchar(500),
[Module] varchar(500),
[Staff No] varchar(50),
[Staff] varchar(1000),
[Hours] decimal(18,2),
[Rate] decimal(18,2),
[Cost To Company] decimal(18,8),
[BusinessUnit] varchar(1000),
[BillableHours] decimal(18,2),
[NonBillableHours] decimal(18,2),
[TimeOffHours] decimal(18,2),
[BillingTypeID] int,
[EntityID] int,
[ProjectID] int,
[UserID] int
)

--Populate Temp Table
INSERT INTO @Temp
SELECT 
Da.Date,
isnull(E.AccountNum, E.EntityID), 
isnull(E.Company,''),
isnull(P.ProjectNum,convert(varchar,P.ProjectID)),
isnull(P.ProjectName,''),
isnull(M.ModuleName,''),
isnull(S.StaffNum,S.StaffID),
S.Staff,
(CASE WHEN isnull(WT.Value,'') NOT like '%Holiday%' THEN DateDiff(n, DA.[Date], DA.EndDate) /60.00 ELSE 0 END ) as [Hours],
DA.Overriderate as [Rate],
ISNULL(SCTC.EstHourlyCost, S.CosttoCompany )  as [CostToCompany],
ISNULL(LBusUnit.Value, '') AS [BusinessUnit],
CASE WHEN BillingStatusID = 0  THEN (DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [BillableHours],
CASE WHEN BillingStatusID <> 0 THEN (DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [NonBillableHours],
CASE WHEN isnull(WT.Value,'') like '%Leave%' THEN (DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [TimeOffHours],
CASE WHEN [BillingTypeID] = 7 THEN 7 ELSE CASE WHEN  (RCA.ConsultantID) is not null THEN 6 ELSE CASE WHEN [BillingTypeID]= 2 THEN 2 ELSE CASE WHEN isnull(RCR.IsFixedMonthlyRate,0) =1 THEN 1 ELSE CASE WHEN isnull(RCR.IsFixedMonthlyRate,0) =0 THEN  0 END END END END END as [BillingTypeID],
-- 0=hourly rate per user, 1=fixed rate per user (regardless of hours), 2=fixed rate per project, 3=Milestone based, 4=Adhoc, 5=SLA, 6=Fixed Client Rate, 7=Internal
P.EntityID, P.[ProjectID], DA.[ForUserID]
FROM	(	
--Timesheets already authorised
SELECT UserID as [ForuserID], ProjectID, ModuleID , null as [DevapptStatus], Timesheetdate as [Date], dateadd(n,TotalHours * 60.00 ,Timesheetdate) as [EndDate],EntityID, Notes, [Subject], ClientRef , overriderate,isnull(BillingStatusID,0) as [BillingstatusID],isnull(LineStatusID,1) as [LineStatusId]
FROM TimesheetBilling
WHERE Timesheetdate Between @LocalStartDate AND @LocalEndDate
AND ProjectID = @LocalProjectId

) DA
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON DA.ForUserID = U.UserID
LEFT JOIN (SELECT StaffID,CosttoCompany, CASE WHEN isnull(Nickname,'') = '' THEN Firstname ELSE NickName END + ' ' + isnull(surname,'') as [Staff], StaffNum, JobDepartment, IsPermanent, DoNotShowOnBillingReport FROM Staff) S
ON U.StaffID = S.StaffID 
LEFT JOIN (SELECT StaffID, ValidFrom , ValidTo, EstHourlyCost FROM StaffCost ) SCTC
ON S.StaffID = SCTC.StaffID AND DA.[Date] BETWEEN SCTC.ValidFrom AND SCTC.ValidTo 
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
LEFT JOIN (SELECT ProjectID, max(BillingTypeID) as [BillingTypeID] FROM ProjectBilling WHERE BillingTypeID <> 6 GROUP BY ProjectID) PBT
ON P.ProjectID = PBT.ProjectID
LEFT JOIN (SELECT distinct ConsultantID, ProjectID, ValidFrom, ValidTo,RateAmount FROM RateCardAmount WHERE IsFixedClientRate = 1  ) RCA
ON S.StaffID = RCA.ConsultantID AND P.ProjectID = RCA.ProjectID AND DA.Date Between RCA.ValidFrom AND RCA.ValidTo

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
WHERE TimesheetDate < DateAdd(Month,1,@LocalEndDate)
AND OJD.JobDepartmentID is null
AND (ISNULL(@LocalProjectID,0) = 0 OR TS.ProjectID = @LocalProjectID)
GROUP BY  year(TimesheetDate), month(TimesheetDate), U.StaffID, TS.UserID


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
INSERT INTO @TSReport ([UserName], [StaffNum], [ProjectBusinessUnit], [Module] , [Hours],[BillingType], [CostToCompany],[CostToCompanyTotal], [Rate], [CapturedRate], Rank3,Rank2,Rank1,
[BillableHours],[NonBillableHours], TimeOffHours,EntityID, BillingTypeID,[ProjectID],UserID, Currency, ROE)
SELECT 
Staff as [Description], 
[Staff No],
[BusinessUnit] , null /*Module*/ as [Module], 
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
isnull([Cost To Company],0) + (isnull(SCO.[OverheadAmtPerPerson] ,0) / SD.TotalHrsForMonth )   as [HourlyCTCInclInfra],
sum(isnull([Hours],0)) * (isnull([Cost To Company],0) + (isnull(SCO.[OverheadAmtPerPerson] ,0) / SD.TotalHrsForMonth )) as [TotalCTCInclInfra],
isnull([Rate],0),
ISNULL([Rate],0),
Staff as [Rank3],
Staff as [Rank2],
3 as [Rank1],
sum([BillableHours]) as [BillableHours],
sum([NonBillableHours]) as [NonBillableHours] ,
sum([TimeOffHours]) as [TimeOffHours] ,
T.EntityID, BillingTypeID,[ProjectID],T.UserID,
ER.Currency,
ER.ROE
FROM @Temp T
LEFT JOIN (SELECT EntityID, Currency FROM Entity) E
ON T.EntityID = E.EntityID
LEFT JOIN (SELECT ExchangeRateID, Currency, Rate As [ROE], IsDefault FROM ExchangeRates) ER
ON (E.Currency = ER.ExchangeRateID) OR (isnull(E.Currency,0) = 0 AND ER.IsDefault =1)
LEFT JOIN (SELECT  * FROM  @Split) SD
ON SD.UserID = T.UserID  AND year(T.TSDate  ) = SD.TSYear AND month(T.TSDate) = SD.TSMonth
LEFT JOIN (SELECT  *	FROM StaffCostOverhead) SCO
ON Month(SCO.Period) = SD.[TSMonth] AND  Year(SCO.Period) = SD.[TSYear] 
Group By  [Cost To Company],[Rate],Staff, [Staff No], /*Module,*/ Company,[Project No],Project, BusinessUnit,BillingTypeID,/*IsFixedMonthlyRate,*/ T.[EntityID], BillingTypeID,[ProjectID], T.UserID, ER.Currency, ER.ROE, 
SCO.OverheadAmtPerPerson, SD.TotalHrsForMonth  


UPDATE @TSReport 
SET [Total Rate]  = round([Rate] * CASE WHEN isnull(BillingTypeId,0) <> 0  THEN BillableHours + NonBillableHours + TimeOffHours  ELSE BillableHours END,2)


UPDATE @TSReport
SET [Rate] = [Rate] * isnull(ROE,1),
[Total Rate]  = [Total Rate] * ROE


UPDATE @TSReport
SET GP = isnull([Total Rate],0) - isnull(CostToCompanyTotal,0) ,
GPPercent = CASE WHEN isnull([Total Rate],0) > 0 AND   isnull(CostToCompanyTotal,0) > 0 THEN ((isnull([Total Rate],0) - isnull(CostToCompanyTotal,0)) /  isnull([Total Rate],0)) * 100 ELSE 0 END


--Details
SELECT [UserName],ProjectName,BillingType,
CASE WHEN isnull(BillingTypeId,0) = 0 THEN 
	CASE WHEN Sum(isnull([BillableHours],0) ) <> 0 THEN
	sum(TS.[Total Rate]) / Sum(isnull([BillableHours],0) )  
	ELSE avg(isnull(TS.Rate,0)) END
ELSE 0 END as [TimeAndMaterialBillingRate],
sum(CASE WHEN isnull(BillingTypeId,0) = 0 THEN BillableHours ELSE 0 END) as [TMBillableHrs],
sum(CASE WHEN isnull(BillingTypeId,0) = 0 THEN NonBillableHours ELSE 0 END) as [TMNonBillableHrs],
CASE WHEN isnull(BillingTypeId,0) <> 0 THEN sum(TS.[Total Rate]) / Sum([Hours] ) ELSE 0 END  as [FixedBillingRate],
sum(CASE WHEN isnull(BillingTypeId,0) <> 0 THEN [Hours]  ELSE 0 END) as [FixedBillableHrs],
sum(CASE WHEN isnull(BillingTypeId,0) <> 0 THEN NonBillableHours ELSE 0 END) as [FixedNonBillableHrs],
sum(TimeOffHours) as [TimeOffHours],
sum([Hours]) as [TotalHrs],
sum(TS.[Total Rate]) as [BillingTotal],
sum(CostToCompanyTotal) as [CostToCompanyTotal],
sum(isnull(TS.[Total Rate],0) - isnull(CostToCompanyTotal,0)) as [Profit],
--round(CASE WHEN sum(isnull(CostToCompanyTotal,0)) <> 0 THEN (sum(isnull(TS.[Total Rate],0)) - sum(isnull(CostToCompanyTotal,0))) / sum(isnull(CostToCompanyTotal,0)) ELSE 0 END * 100,2) as [Margin]
round(CASE WHEN sum(isnull(TS.[Total Rate],0)) <> 0 THEN (sum(isnull(TS.[Total Rate],0)) - sum(isnull(CostToCompanyTotal,0))) / sum(isnull(TS.[Total Rate],0)) ELSE 0 END * 100,2) as [Margin]
FROM @TSReport TS
LEFT JOIN (SELECT EntityID, Company, AccountNum FROM Entity) E
ON TS.EntityID = E.EntityID
LEFT JOIN (SELECT ProjectID, ProjectNum, ProjectName, DivID FROM Projects) P
ON TS.ProjectID = P.ProjectID
LEFT JOIN Lookup LD
ON P.DivId = LD.Lookupid
LEFT JOIN (SELECT max(NoteID) as [NoteID], EntityID, ProjectID FROM Notes N LEFT JOIN Lookup LNT ON N.NoteTypeID = LNT.LookupID WHERE LNT.Value like '%billing%' group by EntityID, ProjectID ) NM
ON TS.EntityID = NM.EntityID AND TS.ProjectID = NM.ProjectID
LEFT JOIN (SELECT NoteID, isnull([Description], [Subject]) as [Note] FROM Notes) N
ON NM.NoteID = N.NoteID
GROUP BY  [UserName],ProjectName,BillingType,BillingTypeId
ORDER BY Username

SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO