SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Timesheet_User_Summary]
(
	@StartDate datetime,
	@EndDate datetime
)

AS

-------------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	2021-07-06
-------------------------------------

--DECLARE @StartDate datetime = '2021-06-01'
--DECLARE @EndDate datetime = '2021-06-30'

SET @EndDate = DATEADD(day,1,@EndDate)

--cv_UserSummaryReport
SELECT
	A.[Project Division],
	A.[Staff Number] AS [Staff Number],
	A.[Staff Name] AS [Staff Number] ,
	A.[Staff Business Unit] AS [Staff Business Unit],
	A.[Client Business Category] as [Client Industry],
	A.Client,
	A.[Project Code - Name],
	A.[Work Code],value,
	--A.[Project Business Unit],
	A.[Project Rate Type],
	A.[Contract Type],
	A.BillingClassification AS [Billing Classification],
	A.Region,
	A.[Total Hours],
	A.[Billable Hours],
	A.[Non-Billable Hours],
	A.[Time-off Hours],
	A.[Time-off Sick],
	A.[Time-off Annual],
	A.[Time-off Other],
	A.[Cost to Company],
	A.[RateAmount]
FROM (

SELECT
	A.[Project Division],
	A.[Staff Number],
	A.[Staff Name],
	A.[Staff Business Unit],
	A.[Client Business Category],
	A.Client,
	A.[Project Code - Name],
	A.[Work Code],
	a.value,
	A.[Project Business Unit],
	A.[Project Rate Type],
	A.[Contract Type],
	A.BillingClassification,
	A.Region,
	A.[Time Period],
	dbo.fnFormatNumber(SUM(A.[Total Hours])) AS [Total Hours],
	dbo.fnFormatNumber(SUM(A.BillableHours)) AS [Billable Hours],
	dbo.fnFormatNumber(SUM(A.NonBillableHours)) AS [Non-Billable Hours],
 dbo.fnFormatNumber(sum([Time-off Hours])) as [Time-off Hours],
	dbo.fnFormatNumber(sum([Time-off Sick]))AS [Time-off Sick],
	dbo.fnFormatNumber(SUM([Time-off Annual])) as [Time-off Annual],
	dbo.fnFormatNumber(SUM([Time-off Other])) as [Time-off Other],
	1 AS [Rank],
	A.[Staff Name] AS [Rank2],
	A.[Cost to Company],
	A.[RateAmount] 
FROM (
	SELECT 
		ISNULL(PDIV.Value,'') as [Project Division],
		ISNULL(S.StaffNum,'') AS [Staff Number],
		ISNULL(S.Staff,'') AS [Staff Name],
		ISNULL(LSBU.Value,'') AS [Staff Business Unit],
		ISNULL(LEBC.Value,'') AS [Client Business Category],
		ISNULL(E.Company,'') AS [Client],
		ISNULL(P.ProjectNum,'') + ' - ' + ISNULL(P.ProjectName,'') AS [Project Code - Name],
		isnull(M.ModuleName,'') as [Work Code],
		ISNULL(LBusUnit.Value,'') AS [Project Business Unit],
		ISNULL(LBS.Value,'') AS [Project Rate Type],
		ISNULL(LHRL.Value,'') AS [Contract Type],
		S.JobDiscr AS [BillingClassification],
		LDiv.Value AS [Region],
		'' AS [Time Period],
		sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) AS [Total Hours],
		CASE WHEN DA.BillingStatusID = 0  THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [BillableHours],
		CASE WHEN DA.BillingStatusID = 1  THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [NonBillableHours],
		round(isnull(S.CosttoCompany,0),2) as [Cost to Company],
		CASE WHEN isnull(M.ModuleName,'') like '%ANNUAL LEAVE%' THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [Time-off Annual],
		CASE WHEN isnull(M.ModuleName,'') like '%SICK LEAVE%' THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [Time-off Sick],
		CASE WHEN isnull(M.ModuleName,'') in ('FAMILLY RESPONSIBILITY LEAVE','STUDY LEAVE','MATERTIY / PATERNITY LEAVE','DISCRETIONARY LEAVE','PUBLIC HOLIDAY','TIME-OFF (IN LIEU OF OVERTIME)') THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [Time-off Other],
		CASE WHEN isnull(M.ModuleName,'') in ('SICK LEAVE','ANNUAL LEAVE','FAMILLY RESPONSIBILITY LEAVE','STUDY LEAVE','MATERTIY / PATERNITY LEAVE','DISCRETIONARY LEAVE','PUBLIC HOLIDAY','TIME-OFF (IN LIEU OF OVERTIME)') THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [Time-off Hours],
				
		RCR.[RateAmount],WT.Value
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
	LEFT JOIN (SELECT StaffID, isnull(firstname,'') + ' ' + isnull(surname,'') as [Staff], StaffNum, JobDepartment, IsPermanent, Jobdiscr, Departmentid, HRLocation,CosttoCompany FROM Staff) S
		ON U.StaffID = S.StaffID
	LEFT JOIN Lookup LHRL
		ON LHRL.LookupID = S.HRLocation
	LEFT JOIN Lookup LSBU 
		ON LSBU.LookupID = S.JobDepartment
	LEFT JOIN Lookup LDiv 
		ON LDiv.LookupID = S.Departmentid
	LEFT JOIN (SELECT ProjectID, ProjectNum, ProjectName, EntityID,DivID, projectTypeID, JobDepartmentID, BillingStatusID FROM Projects) P
		ON DA.ProjectID = P.ProjectID
	LEFT JOIN Lookup PDIV
		ON P.DivID = PDIV.LookupID
	LEFT JOIN Lookup LBS
		ON LBS.LookupID = P.BillingStatusID
	LEFT JOIN (SELECT ProjectID, Min(StaffID) as [StaffID] FROM ProjectManagers Group by ProjectID) PM
		ON P.ProjectID = PM.ProjectID
	LEFT JOIN (SELECT ModuleID, ModuleName,TimesheetReportCatID,[Status] FROM Modules) M
		ON DA.ModuleID = M.ModuleID
	LEFT JOIN (SELECT * FROM Lookup) WT
		ON M.TimesheetReportCatID = WT.Lookupid
	LEFT JOIN (SELECT EntityID, Company, AccountNum, BusCatID FROM Entity) E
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

	LEFT JOIN ( SELECT SLi.StaffID, SLi.ChangedToDeptID , convert(varchar,SLi.EffectiveDate,111) as [EffectiveDate], convert(varchar,isnull(min(slii.Effectivedate),'3000/12/31'),111) as [ToDate]
						FROM Staff_Log  SLi 
						LEFT JOIN (SELECT StaffID, EffectiveDate  FROM  Staff_Log ) SLii
							ON SLi.StaffID = SLii.StaffID  AND convert(varchar,SLi.EffectiveDate,111) < convert(varchar,SLii.EffectiveDate,111) 
						GROUP BY SLi.StaffID,  convert(varchar,SLi.EffectiveDate,111),ChangedToDeptID 
						) SL 
		ON S.StaffID = SL.StaffID
	AND  ( SL.EffectiveDate BETWEEN @StartDate AND @EndDate  OR SL.toDate BETWEEN @StartDate AND @EndDate  OR  (SL.EffectiveDate <= @StartDate AND SL.ToDate >= @EndDate ))

	 WHERE (DA.[Date] BETWEEN @StartDate AND @EndDate) AND  (isnull(SL.ChangedToDeptID , S.JobDepartment) in ( 0 ) OR '0' = convert(varchar,'0'))
	GROUP BY S.StaffNum, 
		LSBU.Value, 
		LEBC.Value,
		LHRL.Value,
		P.ProjectNum, 
		LBS.Value, 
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
		PDIV.Value
) A
GROUP BY A.[Project Division], A.[Staff Number],
	A.[Staff Name],
	A.[Staff Business Unit],
	A.[Client Business Category],
	A.Client,
	A.[Project Code - Name],
	A.[Project Business Unit],
	A.[Project Rate Type],
	A.[Contract Type],
	A.BillingClassification,
	A.Region,
	A.[Time Period],
	A.[Work Code],
	A.[Cost to Company],
	A.[RateAmount],A.Value

) A
ORDER BY A.Rank2,
	A.Rank
GO