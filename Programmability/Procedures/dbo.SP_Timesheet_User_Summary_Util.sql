SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Timesheet_User_Summary_Util]
(
@Start AS INT,
@Length AS INT,        
@SortBy as int ,        
@SortOrder as  Varchar(8000),  
@StartDate datetime,
@EndDate datetime,
@Wildcard nvarchar(max),
@Division nvarchar(max),
@BusinessUnit nvarchar(max),
@KeyIDs nvarchar(max) = null
)

AS

-------------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	2021-07-06
-------------------------------------

--DECLARE @StartDate datetime = '2021-06-01'
--DECLARE @EndDate datetime = '2021-06-30'


IF @Length = -1 Set @Length = 2147483647  

SET @EndDate = DATEADD(day,1,@EndDate)

SELECT outtbl.* into #tmptbl
FROM (
SELECT
COUNT (*) OVER () AS [RowCount],
ROW_NUMBER() OVER (ORDER BY
B.Rank2,B.Rank
) AS [Key],*
FROM
(
Select
	A.[ProjectDivision],
	A.Client,
	A.Industry,
	A.[ProjectCode],
	A.[ProjectName],
	A.[ServiceType] as [ProjectService],
	A.[ProjectServiceCategory],
	A.[ProjectBusinessUnit],
	A.[ClientAccountNumber],
	A.[StaffNumber],
	A.[StaffName],
	A.StaffPicture,
	A.[StaffBusinessUnit],
	A.StaffBillingStatus,
	A.[DeliveryManager],
	A.[WorkCode],
	A.[ProjectRateType],
	A.[ContractType],
	A.Region as [StaffDivision],
	A.[TotalHours],
	A.[BillableHours],
	A.[NonBillableHours],
	A.[CosttoCompany],
	A.[Rank],
	A.Rank2
FROM (

SELECT
	A.[ProjectDivision],
	A.[StaffNumber],
	A.[StaffName],
	A.StaffPicture,
	A.[StaffBusinessUnit],
	A.[StaffBillingStatus],
	A.[ClientBusinessCategory],
	A.Client,
	A.[ClientAccountNumber],
	A.[ProjectCode],
	A.[ProjectName],
	A.[WorkCode],
	a.[TimesheetReportCat],
	A.[ProjectBusinessUnit],
	A.[ProjectRateType],
	A.[ContractType],
	A.Industry,
	A.[ServiceType],
	A.[ProjectServiceCategory],
	A.BillingClassification,
	A.Region,
	A.[DeliveryManager],
	A.[TimePeriod],
	SUM(A.[TotalHours]) AS [TotalHours],
	SUM(A.BillableHours) AS [BillableHours],
	SUM(A.NonBillableHours) AS [NonBillableHours],
	sum([TimeoffHours]) as [TimeoffHours],
	sum([TimeoffSick]) AS [TimeoffSick],
	SUM([TimeoffAnnual]) as [TimeoffAnnual],
	SUM([TimeoffOther]) as [TimeoffOther],
	1 AS [Rank],
	A.[StaffName] AS [Rank2],
	A.[CosttoCompany],
	A.[RateAmount]
FROM (
	SELECT 
		CASE WHEN ISNULL(PDIV.Value,'') = 'DVT INTERNAL' THEN 'INTERNAL' ELSE ISNULL(PDIV.Value,'') END as [ProjectDivision],
		ISNULL(S.StaffNum,'') AS [StaffNumber],
		ISNULL(S.Staff,'') AS [StaffName],
		ISNULL(S.StaffPicture,'') AS [StaffPicture],
		ISNULL(LSBU.Value,'') AS [StaffBusinessUnit],
		ISNULL(LEBC.Value,'') AS [ClientBusinessCategory],
		ISNULL(STBS.Value,'') as [StaffBillingStatus],
		ISNULL(E.Company,'') AS [Client],
		ISNULL(E.AccountNum,'') as [ClientAccountNumber],
		ISNULL(P.ProjectNum,'') + ' - ' + ISNULL(P.ProjectName,'') AS [ProjectCodeName],
		ISNULL(P.ProjectNum,'') as [ProjectCode],
		ISNULL(P.ProjectName,'') as [ProjectName],
		isnull(M.ModuleName,'') as [WorkCode],
		ISNULL(LBusUnit.Value,'') AS [ProjectBusinessUnit],
		ISNULL(PRT.Value,'') AS [ProjectRateType],
		ISNULL(LHRL.Value,'') AS [ContractType],
		ISNULL(LI.Value,'') as [Industry],
		ISNULL(Pprio.Value,'') as [ServiceType],
		ISNULL(PRC.Value,'') as [ProjectServiceCategory],
		ISNULL(SPM.FirstName,'') + ' ' + ISNULL(SPM.Surname,'') as [DeliveryManager],
		S.JobDiscr AS [BillingClassification],
		LDiv.Value AS [Region],
		'' AS [TimePeriod],
		sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) AS [TotalHours],
		CASE WHEN DA.BillingStatusID = 0  THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [BillableHours],
		CASE WHEN DA.BillingStatusID NOT IN (0,2) THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [NonBillableHours],
		round(isnull(S.CosttoCompany,0),2) as [CosttoCompany],
		CASE WHEN isnull(M.ModuleName,'') like '%ANNUAL LEAVE%' THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [TimeoffAnnual],
		CASE WHEN isnull(M.ModuleName,'') like '%SICK LEAVE%' THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [TimeoffSick],
		CASE WHEN isnull(M.ModuleName,'') in ('FAMILLY RESPONSIBILITY LEAVE','STUDY LEAVE','MATERTIY / PATERNITY LEAVE','DISCRETIONARY LEAVE','PUBLIC HOLIDAY','TIME-OFF (IN LIEU OF OVERTIME)') THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [TimeoffOther],
		CASE WHEN isnull(M.ModuleName,'') in ('SICK LEAVE','ANNUAL LEAVE','FAMILLY RESPONSIBILITY LEAVE','STUDY LEAVE','MATERTIY / PATERNITY LEAVE','DISCRETIONARY LEAVE','PUBLIC HOLIDAY','TIME-OFF (IN LIEU OF OVERTIME)') THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [TimeoffHours],
				
		ISNULL(RCR.[RateAmount],PFB.Amount) as [RateAmount],
		WT.Value as [TimesheetReportCat]
	FROM
		(	
			--Timesheets not yet authorised
			SELECT ForUserID, ProjectID, ModuleID,DevApptStatus,[Date],EndDate,EntityID,Notes,[Subject],DA.GeneralDescription, null as [OverrideRate], isnull(T.NeedInvoice,0) as [BillingStatusID], 1 as [LineStatusID]
			FROM DevAppointment DA
			LEFT JOIN (SELECT TimesheetID, DevApptID,NeedInvoice FROM Timesheet) T
				ON DA.DevApptID = T.DevApptID
			WHERE isnull(T.TimesheetID,0) NOT in (SELECT TimesheetID FROM TimesheetBilling)
			
			UNION ALL
			--Timesheets already authorised
			SELECT UserID, ProjectID, ModuleID, null as [DevapptStatus], Timesheetdate, dateadd(n,TotalHours * 60.00 ,Timesheetdate),EntityID, Notes, [Subject], ClientRef , overriderate,isnull(BillingStatusID,0),isnull(LineStatusID,1)
			FROM TimesheetBilling
		) DA
	LEFT JOIN (SELECT UserID, StaffID FROM Users) U
		ON DA.ForUserID = U.UserID
	LEFT JOIN (SELECT StaffID, isnull(firstname,'') + ' ' + isnull(surname,'') as [Staff], StaffNum,StaffPicture, JobDepartment, IsPermanent, Jobdiscr, Departmentid, HRLocation,CosttoCompany,StaffTypeID FROM Staff) S
		ON U.StaffID = S.StaffID
	Left Join Lookup STBS
	ON S.StaffTypeID = STBS.LookupID
	LEFT JOIN Lookup LHRL
		ON LHRL.LookupID = S.HRLocation
	LEFT JOIN Lookup LSBU 
		ON LSBU.LookupID = S.JobDepartment
	LEFT JOIN Lookup LDiv 
		ON LDiv.LookupID = S.Departmentid
	LEFT JOIN (SELECT ProjectID, ProjectNum, ProjectName, EntityID,DivID, projectTypeID, JobDepartmentID, BillingStatusID, ProjPriority, ProjectReportCategoryID  FROM Projects) P
		ON DA.ProjectID = P.ProjectID
	LEFT JOIN Lookup PDIV
		ON P.DivID = PDIV.LookupID
	LEFT JOIN (SELECT LookupID, Value FROM Lookup WHERE Class LIKE 'Billing Status'
			UNION ALL SELECT 0, 'Billable'  
			UNION ALL SELECT 1, 'Non-Billable'  
			UNION ALL SELECT 2, 'In Progress'  
			UNION ALL SELECT 3, 'Overtime'  
			UNION ALL SELECT 4, 'Non-Billable, No Cost') LBS
		ON LBS.LookupID = P.BillingStatusID
	LEFT JOIN Lookup PRT
		ON P.ProjectTypeID = PRT.LookupID
	LEFT JOIN (SELECT ProjectID, Min(StaffID) as [StaffID] FROM ProjectManagers Group by ProjectID) PM
		ON P.ProjectID = PM.ProjectID
	LEFT JOIN (SELECT ModuleID, ModuleName,TimesheetReportCatID,[Status] FROM Modules) M
		ON DA.ModuleID = M.ModuleID
	LEFT JOIN (SELECT * FROM Lookup) WT
		ON M.TimesheetReportCatID = WT.Lookupid
	LEFT JOIN (SELECT EntityID, Company, AccountNum, BusCatID, IndustryID FROM Entity) E
		ON DA.EntityID = E.EntityID
	LEFT JOIN Lookup LEBC
		ON LEBC.LookupID = E.BusCatID
	LEFT JOIN (SELECT LookupID, Value FROM Lookup) LS
		ON DA.DevApptStatus = LS.LookupID
	LEFT JOIN (SELECT ProjectID, ModuleID, ConsultantID, max(RateAmount) as [RateAmount] FROM RateCardAmount WHERE isnull(IsCostToCompany,0) = 0 GROUP BY ProjectID, ModuleID,ConsultantID) RCR
		ON DA.ProjectID = RCR.ProjectID AND DA.ModuleID = RCR.ModuleID AND S.StaffID = RCR.ConsultantID
	LEFT JOIN (SELECT ProjectID, ModuleID, ConsultantID, max(RateAmount) as [RateAmount] FROM RateCardAmount WHERE isnull(IsCostToCompany,0) = 1 GROUP BY ProjectID, ModuleID,ConsultantID) RCC
		ON DA.ProjectID = RCC.ProjectID AND DA.ModuleID = RCC.ModuleID AND S.StaffID = RCC.ConsultantID
	LEFT JOIN Lookup LBusUnit ON LBusUnit.LookupID = P.JobDepartmentID

	LEFT JOIN ( SELECT SLi.StaffID, SLi.ChangedToDeptID , convert(varchar,SLi.EffectiveDate,111) as [EffectiveDate], convert(varchar,isnull(min(convert(varchar,DATEADD(d,-1,SLii.EffectiveDate),111)),'3000/12/31'),111) as [ToDate]
						FROM Staff_Log  SLi 
						LEFT JOIN (SELECT StaffID, EffectiveDate  FROM  Staff_Log ) SLii
							ON SLi.StaffID = SLii.StaffID  AND convert(varchar,SLi.EffectiveDate,111) < convert(varchar,DATEADD(d,-1,SLii.EffectiveDate),111) 
						GROUP BY SLi.StaffID,  convert(varchar,SLi.EffectiveDate,111),ChangedToDeptID 
						) SL 
		ON S.StaffID = SL.StaffID
	AND  ( SL.EffectiveDate BETWEEN @StartDate AND @EndDate  OR SL.toDate BETWEEN @StartDate AND @EndDate  OR  (SL.EffectiveDate <= @StartDate AND SL.ToDate >= @EndDate ))
	Left Join Lookup LI
		ON E.IndustryID = LI.LookupID
	Left Join Lookup Pprio
		ON P.ProjPriority = Pprio.LookupID
	LEFt JOIN ProjectFixedBilling PFB
		ON P.ProjectID = PFB.ProjectID AND DA.Date BETWEEN PFB.DateFrom AND PFB.DateTo
	LEFT JOIN Lookup PRC
		ON P.ProjectReportCategoryID = PRC.LookupID
	LEFt JOIN (Select MAX(StaffID) as [StaffID], ProjectID From ProjectManagers Group By ProjectID) PMAN
		ON P.ProjectID = PMAN.ProjectID
	LEFT JOIN STAFF SPM
		ON PMAN.StaffID = SPM.StaffID
	 WHERE (DA.[Date] BETWEEN @StartDate AND @EndDate) AND  (isnull(SL.ChangedToDeptID , S.JobDepartment) in ( 0 ) OR '0' = convert(varchar,'0'))
	 AND (@Wildcard IS NULL OR S.Staff LIKE '%' + @Wildcard + '%' OR S.StaffNum LIKE '%' + @Wildcard + '%' OR E.Company LIKE '%' + @Wildcard + '%'
	  OR E.AccountNum LIKE '%' + @Wildcard + '%' OR LHRL.Value LIKE '%' + @Wildcard + '%' OR M.ModuleName LIKE '%' + @Wildcard + '%')
	  AND (@Division IS NULL OR CharIndex(',' + convert(varchar,S.Departmentid) +',' ,  ',' + @Division + ',') > 0)
	  AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
	GROUP BY S.StaffNum, 
	S.StaffPicture,
		LSBU.Value, 
		LEBC.Value,
		STBS.Value,
		LHRL.Value,
		P.ProjectNum, 
		PRT.Value, 
		S.ispermanent, 
		S.JobDiscr, 
		LDiv.Value, 
		E.Company,
		isnull(P.ProjectName,''),
		isnull(S.StaffNum,''),
		S.Staff,
		Convert(varchar,DA.[Date],111),
		RCR.RateAmount, 
		RCC.RateAmount, 
		M.ModuleName, 
		DA.GeneralDescription, 
		LBusUnit.Value,
		DA.BillingStatusID,
		DA.LineStatusID,
		P.ProjectName,M.ModuleName,
		S.CosttoCompany,
		RCR.[RateAmount],
		WT.Value,
		PDIV.Value,
		LI.Value,
		Pprio.Value,
		E.AccountNum,
		PFB.Amount,
		ISNULL(PRC.Value,''),
		SPM.FirstName,
		SPM.Surname
) A
GROUP BY A.[ProjectDivision], A.[StaffNumber],
	A.[StaffName],
	A.StaffPicture,
	A.[StaffBusinessUnit],
	A.StaffBillingStatus,
	A.[ClientBusinessCategory],
	A.Client,
	A.[ProjectCode],
	A.[ProjectName],
	A.[ProjectRateType],
	A.[ContractType],
	A.BillingClassification,
	A.Region,
	A.[TimePeriod],
	A.[WorkCode],
	A.[CosttoCompany],
	A.[RateAmount],A.[TimesheetReportCat],
	A.Industry,
	A.[ServiceType],
	A.[ProjectBusinessUnit],
	A.[ClientAccountNumber],
	A.[ProjectServiceCategory],
	A.[DeliveryManager]
) A
) B
) outtbl
SELECT C.*
FROM #tmptbl C
WHERE
(@KeyIDs IS NULL OR CharIndex(',' + convert(varchar,C.[Key]) +',' ,  ',' + @KeyIDs + ',') > 0)
AND (C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1))

Drop Table #tmptbl  
GO