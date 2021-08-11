SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_RPT_Hours_Summary] 
(
@UserID nvarchar(4000),
@EntityID nvarchar(4000),
@ProjectID nvarchar(4000),
@ModuleID nvarchar(4000),
@BusinessUnitID nvarchar(4000),
@StartDate datetime,
@EndDate datetime,
@GroupBy nvarchar(50)
)

AS



--Created by	:	Hal Fynn
--Created date	:	2017/01/18 12:00
--Last modified	:	2017/01/18 12:00

--cv_Timesheet_Group_Report

SET ANSI_WARNINGS OFF
SET NOCOUNT ON
/*
DECLARE @UserID as nvarchar(4000)
DECLARE @EntityID as nvarchar(4000)
DECLARE @ProjectID as nvarchar(4000)
DECLARE @ModuleID as nvarchar(4000)
DECLARE @BusinessUnitID  as nvarchar(4000)
DECLARE @StartDate as datetime
DECLARE @EndDate as datetime
DECLARE @GroupBy as varchar(50) --client, project, user, module
SET @GroupBy = 'user' 
SET @UserID = '1'
SET @Entityid = '0'
SET @ProjectID = '0'
SET @ModuleID = '0'
SET @BusinessUnitID = '0'
SET @Startdate = '2016/01/01'
SET @EndDate = '2017/08/01'
*/

DECLARE @AdjustHoursBy as float
SET @AdjustHoursBy = null

--Create Temp Table
DECLARE @Temp TABLE
(
[Acc No] varchar(50),
[Company] varchar(1000),
[Project No] varchar(50),
[Project] varchar(500),
[Module] varchar(500),
[Staff No] varchar(50),
[Staff] varchar(200),
[Date] datetime,
[Hours] decimal(18,2),
[Comments] varchar(4000),
[Rate] decimal(18,2),
[Cost To Company] decimal(18,2),
[GeneralDescription] varchar(500),
[BusinessUnit] varchar(100),
[BillableHours] decimal(18,2),
[NonBillableHours] decimal(18,2),
[InProgressHours] decimal(18,2),
[OKHours] decimal(18,2),
[OnHoldHours] decimal(18,2),
[ErrorHours] decimal(18,2),
[MovedHours] decimal(18,2)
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
Convert(varchar,DA.[Date],111),
sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00),
CASE WHEN LEN(DA.Notes) > 1 THEN LEFT(DA.Notes, 4000) ELSE LEFT(ISNULL(M.ModuleName,''), 4000) END,
CASE WHEN DA.OverrideRate is null THEN ISNULL(RCR.[RateAmount],0) ELSE DA.OverrideRate END ,
ISNULL(RCC.[RateAmount],0),
DA.GeneralDescription,
ISNULL(LBusUnit.Value, '') AS [BusinessUnit],
CASE WHEN DA.BillingStatusID = 0  THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [BillableHours],
CASE WHEN DA.BillingStatusID NOT IN (0,2)  THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [NonBillableHours],
CASE WHEN DA.BillingStatusID = 2  THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [InProgressHours],
CASE WHEN LineStatusID = 1  THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [OKHours],
CASE WHEN LineStatusID = 2  THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [OnHoldHours],
CASE WHEN LineStatusID = 3  THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [ErrorHours],
CASE WHEN LineStatusID = 4  THEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) ELSE 0 END as [MovedHours]
FROM
	(	
		--Timesheets not yet authorised
		SELECT ForUserID, ProjectID, ModuleID,DevApptStatus,[Date],EndDate,EntityID,Notes,[Subject],DA.GeneralDescription, null as [OverrideRate], isnull(T.NeedInvoice,0) as [BillingStatusID], 1 as [LineStatusID]
		FROM DevAppointment DA
		LEFT JOIN (SELECT TimesheetID, DevApptID, NeedInvoice FROM Timesheet) T
			ON DA.DevApptID = T.DevApptID
		WHERE isnull(T.TimesheetID,0) NOT in (SELECT TimesheetID FROM TimesheetBilling)
		
		UNION ALL
		--Timesheets already authorised
		SELECT UserID, ProjectID, ModuleID, null as [DevapptStatus], Timesheetdate, dateadd(n,TotalHours * 60.00 ,Timesheetdate),EntityID, Notes, [Subject], ClientRef , overriderate,isnull(BillingStatusID,0),isnull(LineStatusID,1)
		FROM TimesheetBilling
	) DA
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
	ON DA.ForUserID = U.UserID
LEFT JOIN (SELECT StaffID, isnull(firstname,'') + ' ' + isnull(surname,'') as [Staff], StaffNum, JobDepartment, IsPermanent FROM Staff) S
	ON U.StaffID = S.StaffID
LEFT JOIN (SELECT ProjectID, ProjectNum, ProjectName, EntityID,DivID, projectTypeID, JobDepartmentID FROM Projects) P
	ON DA.ProjectID = P.ProjectID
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
LEFT JOIN (SELECT ProjectID, ModuleID, ConsultantID, max(RateAmount) as [RateAmount] FROM RateCardAmount WHERE isnull(IsCostToCompany,0) = 0 GROUP BY ProjectID, ModuleID,ConsultantID) RCR
	ON DA.ProjectID = RCR.ProjectID AND DA.ModuleID = RCR.ModuleID AND S.StaffID = RCR.ConsultantID
LEFT JOIN (SELECT ProjectID, ModuleID, ConsultantID, max(RateAmount) as [RateAmount] FROM RateCardAmount WHERE isnull(IsCostToCompany,0) = 1 GROUP BY ProjectID, ModuleID,ConsultantID) RCC
	ON DA.ProjectID = RCC.ProjectID AND DA.ModuleID = RCC.ModuleID AND S.StaffID = RCC.ConsultantID
LEFT JOIN Lookup LBusUnit ON LBusUnit.LookupID = P.JobDepartmentID
 --{where}
WHERE (@UserID = '0' OR  CharIndex( ',' + convert(varchar,DA.ForUserId) +',' ,  ',' + @UserID + ',') > 0)
AND (@EntityID = '0' OR  CharIndex( ',' + convert(varchar,DA.EntityID) +',' ,  ',' + @EntityID + ',') > 0)
AND (@BusinessUnitID = '0' OR  CharIndex( ',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnitID + ',') > 0)
AND (@ProjectID = '0' OR  CharIndex( ',' + convert(varchar,DA.ProjectID) +',' ,  ',' + @ProjectID + ',') > 0)
AND (@ModuleID = '0' OR  CharIndex( ',' + convert(varchar,DA.ModuleID) +',' ,  ',' + @ModuleID + ',') > 0)
AND DA.Date between @StartDate and dateadd(day,1,@EndDate)
GROUP BY isnull(E.AccountNum, E.EntityID), isnull(E.Company,''),isnull(P.ProjectNum,convert(varchar,P.ProjectID)),isnull(P.ProjectName,''),isnull(M.ModuleName,''),isnull(S.StaffNum,S.StaffID),S.Staff,Convert(varchar,DA.[Date],111),DA.[Notes],DA.[Subject],DA.OverrideRate, RCR.RateAmount, RCC.RateAmount, M.ModuleName, DA.GeneralDescription, LBusUnit.Value,BillingStatusID,LineStatusID


--Create Report Table
DECLARE @TSReport TABLE
(
[Description] varchar(1000),
[StaffNum] varchar(50),
[StaffName] varchar(200),
[Module] varchar(1000),
[Comments] varchar(4000),
[Date] datetime,
[Hours] decimal(18,2),
[Rate] decimal(18,2),
[Total Rate] decimal(18,2),
[Chargeable] decimal(18,2),
[General Description] varchar(500),
[Rank1] decimal(18,2),
[Rank2] varchar(1000),
[BillableHours] decimal(18,2),
[NonBillableHours] decimal(18,2),
[InProgressHours] decimal(18,2),
[OKHours] decimal(18,2),
[OnHoldHours] decimal(18,2),
[ErrorHours] decimal(18,2),
[MovedHours] decimal(18,2)
)

--Heading (Rank 0)
INSERT INTO @TSReport([Description], StaffNum, StaffName, Rank2,Rank1)
SELECT Distinct 
CASE	
	WHEN @GroupBy like 'client' THEN 'Client: ' + [Company]
	WHEN @GroupBy like 'project' THEN 'Project: (' + [Project No] + ') ' + [Project]
	WHEN @GroupBy like 'module' THEN 'Module: ' + [Module]
	WHEN @GroupBy like 'user' THEN 'User: ' + [Staff]
	WHEN @GroupBy like 'waste' THEN 'Business Unit: ' + [BusinessUnit]
END as [Col1],
CASE	
	WHEN @GroupBy like 'client' THEN ''
	WHEN @GroupBy like 'project' THEN ''
	WHEN @GroupBy like 'module' THEN ''
	WHEN @GroupBy like 'user' THEN [Staff No]
	WHEN @GroupBy like 'waste' THEN ''
END as [Col2],
null as [StaffName],
CASE	
	WHEN @GroupBy like 'client' THEN   [Company]
	WHEN @GroupBy like 'project' THEN  [Project No] + '|' + [Project]
	WHEN @GroupBy like 'module' THEN  [Module]
	WHEN @GroupBy like 'user' THEN  [Staff]
	WHEN @GroupBy like 'waste' THEN [BusinessUnit]
END as [Rank2],
0 as [Rank1]
FROM @Temp 


--Sub heading (Rank 1)
INSERT INTO @TSReport([Description], StaffNum, [Hours], Rank2,Rank1)
SELECT 
  Col1,
  Col2,
  null,
  [Rank2],
  [Rank1]
FROM (
  SELECT Distinct 
    CASE    
        WHEN @GroupBy like 'client' THEN 'Project: (' + [Project No] +') ' + [Project]
        WHEN @GroupBy like 'project' THEN 'Client: ' + [Company]
        WHEN @GroupBy like 'module' THEN 'Project: (' + [Project No] +') ' + [Project]
        WHEN @GroupBy like 'user' THEN 'Client: ' + [Company]
        WHEN @GroupBy like 'waste' THEN 'User: ' + [Staff] 
    END as [Col1],
	CASE    
        WHEN @GroupBy like 'client' THEN ''
        WHEN @GroupBy like 'project' THEN ''
        WHEN @GroupBy like 'module' THEN ''
        WHEN @GroupBy like 'user' THEN ''
        WHEN @GroupBy like 'waste' THEN [Staff No] 
    END as [Col2],
    null as [StaffName],
    CASE    
        WHEN @GroupBy like 'client' THEN   [Company] + '|' + + [Project No] + '|' + [Project]
        WHEN @GroupBy like 'project' THEN  [Project No] + '|' + [Project]  + '|' + [Company]
        WHEN @GroupBy like 'module' THEN  [Module] + '|' + [Project No] + '|' + [Project]
        WHEN @GroupBy like 'user' THEN  [Staff] + '|' + [Company]
        WHEN @GroupBy like 'waste' THEN [BusinessUnit] + '|' + [Staff]
    END as [Rank2],
    1 as [Rank1]
  FROM @Temp 
  GROUP BY [Project No], [Project], Company, Module, [Staff], [BusinessUnit], [Staff No]
)A
WHERE @GroupBy not like 'project' --(not needed in Project report)
GROUP BY [A].[Col1], A.Col2, A.Rank2, A.Rank1


--Sub sub heading (Rank 1.5)
INSERT INTO @TSReport([Description], [Hours], Rank2,Rank1)
SELECT 
  Col1,
  null,
  [Rank2],
  [Rank1]
FROM (
  SELECT Distinct 
    CASE    
        WHEN @GroupBy like 'user' THEN 'Project: (' + [Project No] +') ' + [Project]
        WHEN @GroupBy like 'waste' THEN 'Project: (' + [Project No] + ') ' + [Project]
    END as [Col1],
    CASE    
        WHEN @GroupBy like 'user' THEN  [Staff] + '|' + [Company] + '|' + [Project No] + '|' + [Project]
        WHEN @GroupBy like 'waste' THEN [BusinessUnit] + '|' + [Staff] + '|' + [Project No] + '|' + [Project]
    END as [Rank2],
    1.5 as [Rank1]
  FROM @Temp 
  GROUP BY [Project No], [Project], Company, Module, [Staff], BusinessUnit
)A
WHERE @GroupBy like 'user' OR @GroupBy like 'waste' --(only needed in User report)
GROUP BY [A].[Col1], A.Rank2, A.Rank1


--Details (Rank 3)
INSERT INTO @TSReport ([Description], [StaffNum],[StaffName], [Module], Comments, [General Description], [Date], [Hours],[Rate],[Total Rate], Rank2,Rank1,
[BillableHours],[NonBillableHours],[InProgressHours],[OKHours],[OnHoldHours], [ErrorHours],[MovedHours])
SELECT 
CASE	
	WHEN @GroupBy like 'client' AND @AdjustHoursBy is null THEN Staff
	WHEN @GroupBy like 'project' AND @AdjustHoursBy is null THEN Staff
	WHEN @GroupBy like 'module' AND @AdjustHoursBy is null THEN Staff
	WHEN @GroupBy like 'user' AND @AdjustHoursBy is null THEN ''
	WHEN @GroupBy like 'waste' AND @AdjustHoursBy is null THEN ''
	
	WHEN @GroupBy like 'client' AND @AdjustHoursBy is not null THEN [Company]
	WHEN @GroupBy like 'project' AND @AdjustHoursBy is not null THEN '(' + [Project No] +') ' + [Project]
	WHEN @GroupBy like 'module' AND @AdjustHoursBy is not null THEN [Module]
	WHEN @GroupBy like 'user' AND @AdjustHoursBy is not null THEN [Staff]
	WHEN @GroupBy like 'waste' AND @AdjustHoursBy is not null THEN [Module]
END as [Description],
CASE	
	WHEN @GroupBy like 'client' THEN [Staff No]
	WHEN @GroupBy like 'project' THEN [Staff No]
	WHEN @GroupBy like 'module' THEN [Staff No]
	WHEN @GroupBy like 'user' THEN [Staff No]
	WHEN @GroupBy like 'waste' THEN ''
END as [StaffNum],
CASE	
	WHEN @GroupBy like 'client' THEN [Staff]
	WHEN @GroupBy like 'project' THEN [Staff]
	WHEN @GroupBy like 'module' THEN [Staff]
	WHEN @GroupBy like 'user' THEN [Staff]
	WHEN @GroupBy like 'waste' THEN ''
END as [StaffName],
CASE	
	WHEN @GroupBy like 'client' THEN Module
	WHEN @GroupBy like 'project' THEN Module
	WHEN @GroupBy like 'module' THEN ''
	WHEN @GroupBy like 'user' THEN Module
	WHEN @GroupBy like 'waste' THEN Module
END  as [Module], 
replace(Comments,'#',''), 
replace([GeneralDescription],'#',''),
[Date],
sum([Hours]),
[Rate],
sum([Hours] * [Rate]),
CASE	
	WHEN @GroupBy like 'client' THEN   [Company] + '|' + [Project No] + '|' + [Project]
	WHEN @GroupBy like 'project' THEN  [Project No] + '|' + [Project]  + '|' + [Company]
	WHEN @GroupBy like 'module' THEN  [Module] + '|' + [Project No] + '|' + [Project]
	WHEN @GroupBy like 'user' THEN  [Staff] + '|' + [Company] + '|' + [Project No] + '|' + [Project]
	WHEN @GroupBy like 'waste' THEN [BusinessUnit] + '|' + [Staff] + '|' + [Project No] + '|' + [Project]
END as [Rank2],
3 as [Rank1],
sum([BillableHours]),
sum([NonBillableHours]),
sum([InProgressHours]),
sum([OKHours]),
sum([OnHoldHours]),
sum([ErrorHours]),
sum([MovedHours])
FROM @Temp
Group By  [Date],[Rate],Staff, [Staff No], Module,Company,[Project No],Project, BusinessUnit, replace(Comments,'#',''), replace([GeneralDescription],'#','')

--Sub Sub Total (Rank 4)
INSERT INTO @TSReport([Description], [Hours],[Total Rate], Rank2,Rank1,[BillableHours],[NonBillableHours],[InProgressHours],[OKHours],[OnHoldHours], [ErrorHours],[MovedHours])
SELECT 
  Col1,
  SUM([Hours]),
  SUM([Total Rate]),
  [Rank2],
  [Rank1],
  SUM([BillableHours]),
  SUM([NonBillableHours]),
  SUM([InProgressHours]),
  SUM([OKHours]),
  SUM([OnHoldHours]),
  SUM([ErrorHours]),
  SUM([MovedHours])
FROM (
  SELECT  
    CASE    
        WHEN @GroupBy like 'user' THEN 'Project Total: (' + [Project No] +') ' + [Project]
    END as [Col1],
    isnull([Hours],0) AS [Hours],
    isnull([Hours],0) * isnull([Rate],0) AS [Total Rate],
    CASE    
        WHEN @GroupBy like 'user' THEN  [Staff] + '|' + [Company] + '|' + [Project No] + '|' + [Project]
    END as [Rank2],
    4 as [Rank1],
	[BillableHours],
	[NonBillableHours],
	[InProgressHours],
	[OKHours],
	[OnHoldHours],
	[ErrorHours],
	[MovedHours]
  FROM @Temp 
)A
WHERE @GroupBy  like 'user' --(not needed in User report)
GROUP BY [A].[Col1], A.Rank2, A.Rank1


--Sub Total (Rank 4.5)
INSERT INTO @TSReport([Description], StaffNum, [Hours],[Total Rate], Rank2,Rank1,[BillableHours],[NonBillableHours],[InProgressHours],[OKHours],[OnHoldHours], [ErrorHours],[MovedHours])
SELECT 
  Col1,
  Col2,
  SUM([Hours]),
  SUM([Total Rate]),
  [Rank2],
  [Rank1],
  SUM([BillableHours]),
  SUM([NonBillableHours]),
  SUM([InProgressHours]),
  SUM([OKHours]),
  SUM([OnHoldHours]),
  SUM([ErrorHours]),
  SUM([MovedHours])
FROM (
  SELECT  
    CASE    
        WHEN @GroupBy like 'client' THEN 'Project Total: (' + [Project No] +') ' + [Project]
        WHEN @GroupBy like 'project' THEN 'Client Total: ' + [Company]
        WHEN @GroupBy like 'module' THEN 'Project Total: (' + [Project No] +') ' + [Project]
        WHEN @GroupBy like 'user' THEN 'Client Total: ' + [Company]
        WHEN @GroupBy like 'waste' THEN 'User Total: ' + [Staff]
    END as [Col1],
	CASE    
        WHEN @GroupBy like 'client' THEN ''
        WHEN @GroupBy like 'project' THEN ''
        WHEN @GroupBy like 'module' THEN ''
        WHEN @GroupBy like 'user' THEN ''
        WHEN @GroupBy like 'waste' THEN [Staff No]
    END as [Col2],
    isnull([Hours],0) AS [Hours],
    isnull([BillableHours],0) AS [BillableHours],
	isnull([NonBillableHours],0) AS [NonBillableHours],
	isnull([InProgressHours],0) AS [InProgressHours],
	isnull([OKHours],0) AS [OKHours],
	isnull([OnHoldHours],0) AS [OnHoldHours] ,
	isnull([ErrorHours],0) AS [ErrorHours] ,
	isnull([MovedHours],0) AS [MovedHours],
    isnull([Hours],0) * isnull([Rate],0) AS [Total Rate],
    CASE    
        WHEN @GroupBy like 'client' THEN   [Company] + '|' + [Project No] + '|' + [Project]
        WHEN @GroupBy like 'project' THEN  [Project No] + '|' + [Project]  + '|' + [Company]
        WHEN @GroupBy like 'module' THEN  [Module] + '|' + [Project No] + '|' + [Project]
        WHEN @GroupBy like 'user' THEN  [Staff] + '|' + [Company] + '|ZZZZZZZZZZ'
        WHEN @GroupBy like 'waste' THEN [BusinessUnit] + '|' + [Staff] + '|ZZZZZZZZZZ'
    END as [Rank2],
    4.5 as [Rank1]
  FROM @Temp 
)A
WHERE @GroupBy not like 'project' --(not needed in Project report)
GROUP BY [A].[Col1], A.Col2, A.Rank2, A.Rank1

--Totals (Rank 5)
INSERT INTO @TSReport ([Description], StaffNum, [Hours],[Total Rate], Rank2,Rank1,[BillableHours],[NonBillableHours],[InProgressHours],[OKHours],[OnHoldHours], [ErrorHours],[MovedHours])
SELECT [Description], A.StaffNum, Sum([Hours]), sum(isnull([Total Rate],0)), Rank2, Rank1,
  SUM([BillableHours]),
  SUM([NonBillableHours]),
  SUM([InProgressHours]),
  SUM([OKHours]),
  SUM([OnHoldHours]),
  SUM([ErrorHours]),
  SUM([MovedHours]) 
FROM (
	SELECT
	CASE	
		WHEN @GroupBy like 'client' THEN  'Client Total: ' + [Company]
		WHEN @GroupBy like 'project' THEN 'Project Total: ' +  isnull([Project No] + ' - ','') + [Project]
		WHEN @GroupBy like 'module' THEN  'Module Total: ' + [Module]
		WHEN @GroupBy like 'user' THEN   'User Total: ' + [Staff]
		WHEN @GroupBy like 'waste' THEN 'Business Unit Total: ' + BusinessUnit
	END as [Description],  
	CASE	
		WHEN @GroupBy like 'client' THEN ''
		WHEN @GroupBy like 'project' THEN ''
		WHEN @GroupBy like 'module' THEN  ''
		WHEN @GroupBy like 'user' THEN  [Staff No]
		WHEN @GroupBy like 'waste' THEN ''
	END as [StaffNum],  
	sum([Hours]) as [Hours],
	sum([BillableHours]) AS [BillableHours],
	sum([NonBillableHours]) AS [NonBillableHours],
	sum([InProgressHours]) AS [InProgressHours],
	sum([OKHours]) AS [OKHours],
	sum([OnHoldHours]) AS [OnHoldHours] ,
	sum([ErrorHours]) AS [ErrorHours] ,
	sum([MovedHours]) AS [MovedHours],
	sum(isnull([Hours],0) * isnull([Rate],0)) as [Total Rate],
	CASE	
		WHEN @GroupBy like 'client' THEN   [Company] + '|ZZZZZZZZZZ'
		WHEN @GroupBy like 'project' THEN [Project No] + '|' + [Project] + '|ZZZZZZZZZZ'
		WHEN @GroupBy like 'module' THEN  [Module] + '|ZZZZZZZZZZ'
		WHEN @GroupBy like 'user' THEN  [Staff] +  '|ZZZZZZZZZZ'
		WHEN @GroupBy like 'waste' THEN [BusinessUnit] + '|ZZZZZZZZZZ'
	END as [Rank2],
	5 as [Rank1] 
	FROM @Temp
	Group By  Staff,Module,Company,Project,[Project No],[Staff No], BusinessUnit
	) A
GROUP BY  Rank2, Rank1,A.[Description], A.StaffNum


--Spacer Line
INSERT INTO @TSReport(Rank1, Rank2)
SELECT 6, Rank2 FROM @TSReport where Rank1 in (4,4.5)

--Spacer Line for Totals
INSERT INTO @TSReport([Description],Rank1, Rank2)
SELECT '<BR>',7, Rank2 FROM @TSReport where Rank1 = 5

--Grand Total (Rank 8)
INSERT INTO @TSReport ([Description], [Hours],[Total Rate], Rank2,Rank1,[BillableHours],[NonBillableHours],[InProgressHours],[OKHours],[OnHoldHours], [ErrorHours],[MovedHours])
SELECT [Description], Sum([Hours]), sum(isnull([Total Rate],0)), Rank2, Rank1,
sum([BillableHours]) AS [BillableHours],
sum([NonBillableHours]) AS [NonBillableHours],
sum([InProgressHours]) AS [InProgressHours],
sum([OKHours]) AS [OKHours],
sum([OnHoldHours]) AS [OnHoldHours] ,
sum([ErrorHours]) AS [ErrorHours] ,
sum([MovedHours]) AS [MovedHours] 
FROM (
	SELECT 'Grand Total:' as [Description],  
	sum([Hours]) as [Hours],
	sum([BillableHours]) AS [BillableHours],
	sum([NonBillableHours]) AS [NonBillableHours],
	sum([InProgressHours]) AS [InProgressHours],
	sum([OKHours]) AS [OKHours],
	sum([OnHoldHours]) AS [OnHoldHours] ,
	sum([ErrorHours]) AS [ErrorHours] ,
	sum([MovedHours]) AS [MovedHours],
	sum(isnull([Hours],0) * isnull([Rate],0)) as [Total Rate],
	 'ZZZZZZZZZZ|ZZZZZZZZZZ' as [Rank2],
	8 as [Rank1] 
	FROM @Temp
	) A
GROUP BY  Rank2, Rank1,A.[Description]



IF @AdjustHoursBy is null 
--Standard GroupBy report
BEGIN
	SELECT 
	CASE WHEN Rank1 in (1,1.5) THEN '<H>' WHEN Rank1 in (0,8) THEN '<B>' WHEN Rank1 in (4,4.5,5) THEN '<BI>' ELSE '' END + isnull([Description],'') as [DESCRIPTION], 
	[StaffNum] AS [STAFF NO.], [MODULE] as [WORK CODE] , [COMMENTS], [General Description] AS [Ref No.], convert(varchar,[DATE],103) as [Date], 
	CASE 
	  WHEN Rank1 IN (0,1,1.5,6,7) THEN null
	  WHEN Rank1 IN (3,4,4.5,5,8) THEN cast(isnull([HOURS],0) as money) ELSE Null 
	END as [HOURS],
	CASE WHEN Rank1 in (3) THEN cast(isnull([RATE],0) as money) ELSE null END as  [RATE], 
	CASE WHEN Rank1 in (3,4,4.5,5,8) THEN cast(isnull([TOTAL RATE],0) as money) ELSE null END as [TOTAL RATE],
	CASE 
	  WHEN Rank1 IN (0,1,1.5,6,7) THEN null
	  WHEN Rank1 IN (3,4,4.5,5,8) THEN cast(isnull([BillableHours],0) as money) ELSE Null 
	END as [BILLABLE HOURS],
	CASE 
	  WHEN Rank1 IN (0,1,1.5,6,7) THEN null
	  WHEN Rank1 IN (3,4,4.5,5,8) THEN cast(isnull([NonBillableHours],0) as money) ELSE Null 
	END as [NON-BILLABLE HOURS],
	CASE 
	  WHEN Rank1 IN (0,1,1.5,6,7) THEN null
	  WHEN Rank1 IN (3,4,4.5,5,8) THEN cast(isnull([InProgressHours],0) as money) ELSE Null 
	END as [IN PROGRESS HOURS],
	CASE 
	  WHEN Rank1 IN (0,1,1.5,6,7) THEN null
	  WHEN Rank1 IN (3,4,4.5,5,8) THEN cast(isnull([OKHours],0) as money) ELSE Null 
	END as [OK HOURS],
	CASE 
	  WHEN Rank1 IN (0,1,1.5,6,7) THEN null
	  WHEN Rank1 IN (3,4,4.5,5,8) THEN cast(isnull([OnHoldHours],0) as money) ELSE Null 
	END as [ON-HOLD HOURS],
	CASE 
	  WHEN Rank1 IN (0,1,1.5,6,7) THEN null
	  WHEN Rank1 IN (3,4,4.5,5,8) THEN cast(isnull([ErrorHours],0) as money) ELSE Null 
	END as [ERROR HOURS],
	CASE 
	  WHEN Rank1 IN (0,1,1.5,6,7) THEN null
	  WHEN Rank1 IN (3,4,4.5,5,8) THEN cast(isnull([MovedHours],0) as money) ELSE Null 
	END as [MOVED HOURS]
	FROM @TSReport 
	ORDER BY Rank2, Rank1,[MODULE], [Date]
END

IF @AdjustHoursBy is NOT null 
--GroupBy report with adjusted hours.
BEGIN
	SELECT 
	CASE WHEN Rank1 in (1,1.5) THEN '<H>' WHEN Rank1 in (0,8) THEN '<B>' WHEN Rank1 in (4,4.5,5) THEN '<BI>' ELSE '' END + isnull([Description],'') as [DESCRIPTION], 
	[StaffNum] AS [STAFF NO.],[StaffName] AS [STAFF NAME], [MODULE] as [WORK CODE] , [COMMENTS], [General Description] AS [REF NO.], convert(varchar,[DATE],103) as [DATE], 
	CASE 
	  WHEN Rank1 IN (0,1,1.5,6,7) THEN null
	  WHEN Rank1 IN (3,4,4.5,5,8) THEN cast(round(isnull([HOURS] * @AdjustHoursBy ,0),3) as money) ELSE Null 
	END as [HOURS]
	FROM @TSReport 
	ORDER BY Rank2, Rank1,[MODULE], [Date]
END

SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO