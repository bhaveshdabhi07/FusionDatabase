SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_User_Targets_Monthly]
(@StartDate datetime,
@EndDate datetime,
@UserIDString nvarchar(max),
@Activity nvarchar(max))
AS

---------------------------------------
--CREATED BY	:	Freddy Schlechter
--Created Date	:	2021/02/23


---------------------------------------


--Test Params
--DECLARE @StartDate		as Datetime = '2021/02/01 00:00:00'
--DECLARE @EndDate		as Datetime = '2022/02/01 00:00:00' 
--DECLARE @UserIDString nvarchar(max) = '1'
--DECLARE @Activity nvarchar(max) = 'Calls,Appointments,New Clients,Number Of Quotes'
DECLARE @Count			as int
DECLARE @SSQL			as varchar(8000)




IF OBJECT_ID('tempdb.dbo.#TarTemp', 'U') IS NOT NULL
BEGIN
DROP TABLE #TarTemp
--PRINT 'DONE'
END
IF OBJECT_ID('tempdb.dbo.#WIP', 'U') IS NOT NULL
BEGIN
DROP TABLE #WIP
--PRINT 'DONE'
END

--SET @StartDate = DATEADD(MONTH, -6, GETDATE())
--SET @EndDate = DATEADD(MONTH, 6, GETDATE())

CREATE TABLE #TarTemp 
(
	[ROWNum] int,
	[UserID] int,
	[User] VARCHAR(500),
	[Activity] VARCHAR(500),
	[PeriodType] VARCHAR(500),
	[WEIGHT] INT
)

SET @Count = 0

WHILE @Count < 12 
BEGIN
	SET @SSQL = 
	(SELECT ' ALTER  TABLE #TarTemp ADD [' +  CASE Month(dateadd(Month,@Count,@StartDate)) 
	WHEN 1 THEN 'Jan'
	WHEN 2 THEN 'Feb'
	WHEN 3 THEN 'Mar'
	WHEN 4 THEN 'Apr'
	WHEN 5 THEN 'May'
	WHEN 6 THEN 'Jun'
	WHEN 7 THEN 'Jul'
	WHEN 8 THEN 'Aug'
	WHEN 9 THEN 'Sep'
	WHEN 10 THEN 'Oct'
	WHEN 11 THEN 'Nov'
	WHEN 12 THEN 'Dec'
	END + ' '
	+ convert(varchar,Year(dateadd(Month,@Count,@StartDate)))  + '] varchar(100)')
	EXEC (@SSQL)
	SET @Count = @Count + 1

END

ALTER TABLE #TarTemp ADD [Total] VARCHAR(50)
ALTER TABLE #TarTemp ADD [Target] VARCHAR(50)
ALTER TABLE #TarTemp ADD [Variance] VARCHAR(50)



CREATE TABLE #WIP 
(
	[UserID] INT,
	[Quantity] INT,
	[Activity] VARCHAR(5000),
	[PeriodType] VARCHAR(5000),
	[Target] INT,
	[WEIGHT] INT,
	[Date] DATETIME,
	Month1 FLOAT,
	Month2 FLOAT,
	Month3 FLOAT,
	Month4 FLOAT,
	Month5 FLOAT,
	Month6 FLOAT,
	Month7 FLOAT,
	Month8 FLOAT,
	Month9 FLOAT,
	Month10 FLOAT,
	Month11 FLOAT,
	Month12 FLOAT,
	[RANK1] varchar(500),

)

INSERT INTO #WIP
SELECT 
	[UserID] ,
	[Quantity] ,
	[Activity] ,
	[PeriodType] ,
	[Target] ,
	[WEIGHT] ,
	[Date] ,
	CASE WHEN ([Date]) < (dateadd(month,1,@StartDate)) AND (dateadd(month,0,@StartDate))  <= [Date] THEN  (ISNULL([Quantity],0)) END as [Month1],
	CASE WHEN ([Date]) < (dateadd(month,2,@StartDate)) AND (dateadd(month,1,@StartDate))  <= [Date] THEN  (ISNULL([Quantity],0)) END as [Month2],
	CASE WHEN ([Date]) < (dateadd(month,3,@StartDate)) AND (dateadd(month,2,@StartDate))  <= [Date] THEN  (ISNULL([Quantity],0)) END as [Month3],
	CASE WHEN ([Date]) < (dateadd(month,4,@StartDate)) AND (dateadd(month,3,@StartDate))  <= [Date] THEN  (ISNULL([Quantity],0)) END as [Month4],
	CASE WHEN ([Date]) < (dateadd(month,5,@StartDate)) AND (dateadd(month,4,@StartDate))  <= [Date] THEN  (ISNULL([Quantity],0)) END as [Month5],
	CASE WHEN ([Date]) < (dateadd(month,6,@StartDate)) AND (dateadd(month,5,@StartDate))  <= [Date] THEN  (ISNULL([Quantity],0)) END as [Month6],
	CASE WHEN ([Date]) < (dateadd(month,7,@StartDate)) AND (dateadd(month,6,@StartDate))  <= [Date] THEN  (ISNULL([Quantity],0)) END as [Month7],
	CASE WHEN ([Date]) < (dateadd(month,8,@StartDate)) AND (dateadd(month,7,@StartDate))  <= [Date] THEN  (ISNULL([Quantity],0)) END as [Month8],
	CASE WHEN ([Date]) < (dateadd(month,9,@StartDate)) AND (dateadd(month,8,@StartDate))  <= [Date] THEN  (ISNULL([Quantity],0)) END as [Month9],
	CASE WHEN ([Date]) < (dateadd(month,10,@StartDate)) AND (dateadd(month,9,@StartDate))  <= [Date] THEN  (ISNULL([Quantity],0)) END as [Month10],
	CASE WHEN ([Date]) < (dateadd(month,11,@StartDate)) AND (dateadd(month,10,@StartDate))  <= [Date] THEN  (ISNULL([Quantity],0)) END as [Month11],
	CASE WHEN ([Date]) < (dateadd(month,12,@StartDate)) AND (dateadd(month,11,@StartDate))  <= [Date] THEN  (ISNULL([Quantity],0)) END as [Month12],
	2
FROM 
	(
	--Calls
	 
	SELECT  
		[UserID], 
		Sum(Quantity) as [Quantity], 
		[Activity], 
		[PeriodType],  
		[Target],
		Weight,
		[Date]
	from
		(
		SELECT 
			CallCreatorID as [UserID],
			Count(CallLogID) as [Quantity], 
			'Calls' as [Activity], 
			isnull(UT.PeriodType,'Monthly') as [PeriodType],
			UT.Quantity as [Target],
			UT.Weight,
			[CallDate] AS Date
		FROM CallLog C
		LEFT JOIN (SELECT * FROM UserTargets) UT 
			ON C.CallCreatorID = UT.UserID AND 'Calls' = UT.Activity
		where [CallDate] between @StartDate AND @EndDate
			AND UT.UserTargetID IS NOT NULL
		Group by CallCreatorID,UT.PeriodType,UT.Quantity,UT.Weight, [CallDate]
		
		UNION ALL
		
		--Canvas Calls Log
 		SELECT 
 			CallCreatorID as [UserID],
 			Count(CallLogID) as [Quantity], 
 			'Calls' as [Activity], 
			isnull(UT.PeriodType,'Monthly') as [PeriodType],
			UT.Quantity as [Target],
			UT.Weight,
			[CallDate]
		FROM CanvasCallLog B
		LEFT JOIN (SELECT * FROM UserTargets) UT 
			ON B.CallCreatorID = UT.UserID AND 'Calls' = UT.Activity
		where [CallDate] between @StartDate AND @EndDate
			AND UT.UserTargetID IS NOT NULL
					
		Group by CallCreatorID,UT.PeriodType,UT.Quantity,UT.Weight,[CallDate]
		)A
	group by UserID,Activity,PeriodType ,Target  ,Weight ,Date
	
	UNION ALL 
	--Appointments
	SELECT 
		ForUserID as [UserID], 
		count(AppointmentID), 
		'Appointments' + ' - ' + ISNULL(O.OptVal,''),
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		[Date]
	FROM Appointment A
	LEFT JOIN (SELECT * FROM Options) O 
		ON O.OptNumVal = A.CalColour
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON A.ForUserID = UT.UserID AND 'Appointments' = UT.Activity AND ApptType = O.OptVal
	where [Date] between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
		and isnull(Held,0) = 1
	Group by ForUserID,UT.PeriodType,UT.Quantity,UT.Weight, O.OptVal, [Date]
	
	UNION ALL 
	--Modules
	SELECT 
		U.UserID, 
		count(M.moduleID), 
		'Modules',
		isnull(UT.PeriodType,'Monthly') as [PeriodType],
		UT.Quantity,
		UT.Weight,
		M.EndDate
	FROM Modules M
	LEFT JOIN (SELECT * FROM ModuleAssignees) MA 
		ON M.ModuleID =MA.ModuleID
	LEFT JOIN (SELECT UserID, StaffID,default_customer FROM Users) U 
		ON MA.StaffID = U.Staffid
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON U.UserID = UT.UserID AND 'Modules' = UT.Activity
	where M.EndDate between @StartDate AND @EndDate
		AND Progress = 100
		AND U.UserID is not null
		AND UT.UserTargetID IS NOT NULL
	GROUP BY U.UserID,UT.PeriodType,UT.Quantity,UT.Weight,M.EndDate
	
	UNION ALL 
	--Number of Quotes
	SELECT 
		CreatedBy, 
		Count(docID), 
		'Number Of Quotes',
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		A.DateCreated
	FROM Cost_Estimate_Master A
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON A.CreatedBy = UT.UserID AND 'Number Of Quotes' = UT.Activity
	where isnull(RevisedToDoc,0) = 0
		AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
		AND A.DateCreated Between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group by CreatedBy,UT.PeriodType,UT.Quantity,UT.Weight,A.DateCreated
	
	UNION ALL 
	--Value of Quotes
	SELECT 
		UT.UserID, 
		cast(round(round(sum(isnull(Value,0)),3),2) as money), 
		'Value Of Quotes',
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		CEM.DateCreated
	FROM Cost_Estimate_Master CEM
	LEFT JOIN (SELECT DocID, sum(isnull(Qty,0) * isnull(PriceEx,0) * ((100 - isnull(discperc,0))/100 )) as [Value] FROM Cost_Estimate_Detail WHERE isnull(ComponentOfLineID,0) = 0 Group by DocID) CED 
		ON CEM.DocID = CED.DocID
	LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E 
		ON CEM.Entityid = E.Entityid
	LEFT JOIN (SELECT LookupID, Value  as [UserName] FROM Lookup) L 
		ON E.SalesConsID= L.LookupID
	LEFT JOIN (SELECT UserID, isnull(Firstname,'') + ' ' + isnull(surname,'') as [UserName],default_customer FROM Users) SU 
		ON ltrim(rtrim(L.UserName)) like ltrim(rtrim(SU.UserName))
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON isnull(SU.UserID,CEM.CreatedBy) = UT.UserID AND 'Value Of Quotes' = UT.Activity
	where isnull(RevisedToDoc,0) = 0
		AND CEM.DocStatus in ('Accepted', 'Completed'/*,open*/)
		AND CEM.DateCreated Between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group by UT.UserID,UT.PeriodType,UT.Quantity,UT.Weight,CEM.DateCreated
	
	UNION ALL 

	--Number of Orders

	SELECT 
		CreatedBy,
		count(docID), 
		'Number Of Orders',
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		A.DateCreated
	FROM DEBTOR_Master A
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON A.CreatedBy = UT.UserID AND 'Number Of Orders' = UT.Activity
	WHERE 
	DocType in ('Sales Order', 'Quote')
		AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
		AND A.DateCreated Between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group by CreatedBy,UT.PeriodType,UT.Quantity,UT.Weight,A.DateCreated
	
 
	UNION ALL 

	--Value of Orders
	SELECT 
		UT.UserID, 
		cast(round(round(sum(isnull(Value,0)),3),2) as money), 
		'Value Of Orders',
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		CEM.DateCreated
	FROM DEBTOR_Master CEM
	LEFT JOIN (SELECT DocID, sum(isnull(Qty,0) * isnull(PriceEx,0) * ((100 - isnull(discperc,0))/100 )) as [Value] FROM DEBTOR_Detail WHERE isnull(ComponentOfLineID,0) = 0 Group by DocID) CED 
		ON CEM.DocID = CED.DocID
	LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E 
		ON CEM.Entityid = E.Entityid
	LEFT JOIN (SELECT LookupID, Value  as [UserName] FROM Lookup) L 
		ON E.SalesConsID = L.LookupID
	LEFT JOIN (SELECT UserID, isnull(Firstname,'') + ' ' + isnull(surname,'') as [UserName],default_customer FROM Users) SU 
		ON ltrim(rtrim(L.UserName)) like ltrim(rtrim(SU.UserName	))
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON isnull(SU.UserID,CEM.CreatedBy) = UT.UserID AND 'Value Of Orders' = UT.Activity
	where Docstatus in ('Completed', 'Accepted'/*,open*/)
		AND CEM.DateCreated Between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group by UT.UserID,UT.PeriodType,UT.Quantity,UT.Weight,CEM.DateCreated

	UNION ALL
	--Timesheet hours
	SELECT 
		DeveloperID, 
		Sum(HoursDone), 
		'Timesheet Hours',
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		A.TimesheetDate  
	FROM Timesheet A
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON A.DeveloperID = UT.UserID AND 'Timesheet Hours' = UT.Activity
	where A.TimesheetDate between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group By DeveloperID,UT.PeriodType,UT.Quantity,UT.Weight,A.TimesheetDate

	UNION ALL
	--New Clients
	SELECT 
		EntityCreatorID, 
		Count(EntityID), 
		'New Clients',
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		A.DateAdded
	FROM Entity A
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON A.EntityCreatorID = UT.UserID AND 'New Clients' = UT.Activity
	where A.DateAdded between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group BY EntityCreatorID,UT.PeriodType,UT.Quantity,UT.Weight,A.DateAdded
	
	UNION ALL

	--Updated Contacts	
	SELECT 
		U.UserID as EntityCreatorID,
		Count(EntityContactID), 
		'Contact Updates', 
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		EC.DateModified 	
	FROM EntityContact EC
	LEFT JOIN (SELECT * FROM Users) U 
		on U.Username = EC.modifiedby	
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON U.userID = UT.UserID AND 'Contact Updates' = UT.Activity
	where EC.DateModified between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group BY U.UserID,UT.PeriodType,UT.Quantity,UT.Weight,EC.DateModified


	UNION ALL
	--updated Clients
	SELECT 
		EntityUpdaterID, 
		Count(EntityID), 
		'Client Updates',
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		A.datemodified
	FROM Entity A
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON A.EntityUpdaterID = UT.UserID AND 'Client Updates' = UT.Activity
	where A.datemodified between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group BY EntityUpdaterID,UT.PeriodType,UT.Quantity,UT.Weight,A.datemodified
	

	UNION ALL

	--Added Contacts	
	SELECT 
		U.UserID as EntityCreatorID,
		Count(EntityContactID), 
		'New Contacts', 
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		EC.Dateadded 	
	FROM EntityContact EC
	LEFT JOIN (SELECT * FROM Users) U 
		on U.Username = EC.modifiedby	
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON U.userID = UT.UserID AND 'New Contacts' = UT.Activity
	where EC.Dateadded between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group BY U.UserID,UT.PeriodType,UT.Quantity,UT.Weight,EC.Dateadded

	UNION ALL
	
	--Project Details Updates
	SELECT 
		u.UserID, 
		COUNT(pm.ModifiedBy), 
		'Project Details Updates',
		ISNULL(UT.PeriodType, 'Monthly'), 
		UT.Quantity, 
		UT.Weight,
		pm.DateModified
	FROM Projects p
	LEFT JOIN ProjectModified pm 
		on pm.ProjectID = p.ProjectID
	LEFT JOIN Users u 
		ON u.UserID = pm.ModifiedBy
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON U.userID = UT.UserID AND 'Project Details Updates' = UT.Activity
	where pm.DateModified between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	
	GROUP BY u.UserID,UT.PeriodType, UT.Quantity, UT.Weight,pm.DateModified
	
		UNION ALL
	--GP Details Updates
	SELECT
		SalesRepID,
		Round(sum(price)-sum(cost),2)  , 
		'Gross Profit',
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		A.DateCompleted
	FROM DEBTOR_Master A
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON A.CreatedBy = UT.UserID and  'Gross Profit' = UT.Activity
	Left Join (select DocID,Sum(PriceEx) as price,Sum(CostPriceEx) as Cost from  DEBTOR_Detail group by DocID ) AB 
		on AB.DocID=A.DocID
	WHERE 
	DocType in ('Invoice')
		AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
		AND A.DateCompleted Between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group by SalesRepID,UT.PeriodType,UT.Quantity,UT.Weight,A.DateCompleted

-- GP Percentage
UNION ALL
	SELECT 
		SalesRepID,
		Round((((sum(price)-sum(cost))/sum(price))*100),2)  , 
		'Gross Profit Percentage',
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		A.DateCompleted
	FROM DEBTOR_Master A
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON A.CreatedBy = UT.UserID and  'Gross Profit Percentage' = UT.Activity
	Left Join (select DocID,Sum(PriceEx) as price,Sum(CostPriceEx) as Cost from  DEBTOR_Detail group by DocID ) AB 
		on AB.DocID=A.DocID
	WHERE 
		DocType in ('Invoice')
		AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
		AND A.DateCompleted Between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group by SalesRepID,UT.PeriodType,UT.Quantity,UT.Weight,A.DateCompleted
	
-- Value of invoices
UNION ALL
	SELECT 
		A.SalesRepID,
		SUM(ROUND(DD.priceEx * DD.qty * ((100 - isnull(DD.discperc,0)) / 100) * ((100 + isnull(DD.HandlingFeePerc,0)) / 100) * (DD.TAX /100.00 + 1),2) ),
		'Value of Invoices',
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		A.DateCompleted
	FROM DEBTOR_Master A
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON A.SalesRepID = UT.UserID and  'Value of Invoices' = UT.Activity
	Left Join DEBTOR_Detail DD
		on DD.DocID = A.DocID
	WHERE 
		A.DocType in ('Invoice')
		AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
		AND A.DateCompleted Between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group by A.SalesRepID,UT.PeriodType,UT.Quantity,UT.Weight,A.DateCompleted
--OFFSET BY CREDIT NOTES
UNION ALL
	SELECT 
		A.SalesRepID,
		-SUM(ROUND(DD.priceEx * DD.qty * ((100 - isnull(DD.discperc,0)) / 100) * ((100 + isnull(DD.HandlingFeePerc,0)) / 100) * (DD.TAX /100.00 + 1),2) ),
		'Value of Invoices',
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		A.DateCompleted
	FROM DEBTOR_Master A
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON A.SalesRepID = UT.UserID and  'Value of Invoices' = UT.Activity
	Left Join DEBTOR_Detail DD
		on DD.DocID = A.DocID
	WHERE 
		A.DocType in ('Credit Note')
		AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
		AND A.DateCompleted Between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group by A.SalesRepID,UT.PeriodType,UT.Quantity,UT.Weight,A.DateCompleted


-- Value of SUPPLIER invoices
UNION ALL
	SELECT 
		SalesRepID,
		SUM(ROUND(priceEx * qty * ((100 - isnull(discperc,0)) / 100) * ((100 + isnull(DD.HandlingFeePerc,0)) / 100) * (DD.TAX /100.00 + 1),2) ) , 
		'Value of Costs',
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		A.DateCompleted
	FROM Creditor_Master A
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON A.SalesRepID = UT.UserID and  'Value of Costs' = UT.Activity
	Left Join Creditor_Detail DD
		on DD.DocID = A.DocID
	WHERE 
		DocType in ('Supplier Invoice')
		AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
		AND A.DateCompleted Between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group by SalesRepID,UT.PeriodType,UT.Quantity,UT.Weight,A.DateCompleted
--OFFSET BY SUPPLIER CREDIT NOTES
UNION ALL
	SELECT 
		SalesRepID,
		-SUM(ROUND(priceEx * qty * ((100 - isnull(discperc,0)) / 100) * ((100 + isnull(DD.HandlingFeePerc,0)) / 100) * (DD.TAX /100.00 + 1),2) ) , 
		'Value of Costs',
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		A.DateCompleted
	FROM Creditor_Master A
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON A.SalesRepID = UT.UserID and  'Value of Costs' = UT.Activity
	Left Join Creditor_Detail DD
		on DD.DocID = A.DocID
	WHERE 
		DocType in ('Supplier Credit Note')
		AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
		AND A.DateCompleted Between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group by SalesRepID,UT.PeriodType,UT.Quantity,UT.Weight,A.DateCompleted
	

-- invoices vs supplier invoices
UNION ALL
	SELECT 
		A.SalesRepID,
		SUM(ROUND(DD.priceEx * DD.qty * ((100 - isnull(DD.discperc,0)) / 100) * ((100 + isnull(DD.HandlingFeePerc,0)) / 100) * (DD.TAX /100.00 + 1),2) ),
		'Cost Vs Sales',
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		A.DateCompleted
	FROM DEBTOR_Master A
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON A.SalesRepID = UT.UserID and  'Cost Vs Sales' = UT.Activity
	Left Join DEBTOR_Detail DD
		on DD.DocID = A.DocID
	WHERE 
		A.DocType in ('Invoice')
		AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
		AND A.DateCompleted Between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group by A.SalesRepID,UT.PeriodType,UT.Quantity,UT.Weight,A.DateCompleted
--OFFSET BY CREDIT NOTES
UNION ALL
	SELECT 
		A.SalesRepID,
		-SUM(ROUND(DD.priceEx * DD.qty * ((100 - isnull(DD.discperc,0)) / 100) * ((100 + isnull(DD.HandlingFeePerc,0)) / 100) * (DD.TAX /100.00 + 1),2) ),
		'Cost Vs Sales',
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		A.DateCompleted
	FROM DEBTOR_Master A
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON A.SalesRepID = UT.UserID and  'Cost Vs Sales' = UT.Activity
	Left Join DEBTOR_Detail DD
		on DD.DocID = A.DocID
	WHERE 
		A.DocType in ('Credit Note')
		AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
		AND A.DateCompleted Between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group by A.SalesRepID,UT.PeriodType,UT.Quantity,UT.Weight,A.DateCompleted


-- Value of SUPPLIER invoices
UNION ALL
	SELECT 
		SalesRepID,
		-SUM(ROUND(priceEx * qty * ((100 - isnull(discperc,0)) / 100) * ((100 + isnull(DD.HandlingFeePerc,0)) / 100) * (DD.TAX /100.00 + 1),2) ) , 
		'Cost Vs Sales',
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		A.DateCompleted
	FROM Creditor_Master A
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON A.SalesRepID = UT.UserID and  'Cost Vs Sales' = UT.Activity
	Left Join Creditor_Detail DD
		on DD.DocID = A.DocID
	WHERE 
		DocType in ('Supplier Invoice')
		AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
		AND A.DateCompleted Between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group by SalesRepID,UT.PeriodType,UT.Quantity,UT.Weight,A.DateCompleted
--OFFSET BY SUPPLIER CREDIT NOTES
UNION ALL
	SELECT 
		SalesRepID,
		SUM(ROUND(priceEx * qty * ((100 - isnull(discperc,0)) / 100) * ((100 + isnull(DD.HandlingFeePerc,0)) / 100) * (DD.TAX /100.00 + 1),2) ) , 
		'Cost Vs Sales',
		isnull(UT.PeriodType,'Monthly'),
		UT.Quantity,
		UT.Weight,
		A.DateCompleted
	FROM Creditor_Master A
	LEFT JOIN (SELECT * FROM UserTargets) UT 
		ON A.SalesRepID = UT.UserID and  'Cost Vs Sales' = UT.Activity
	Left Join Creditor_Detail DD
		on DD.DocID = A.DocID
	WHERE 
		DocType in ('Supplier Credit Note')
		AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
		AND A.DateCompleted Between @StartDate AND @EndDate
		AND UT.UserTargetID IS NOT NULL
	Group by SalesRepID,UT.PeriodType,UT.Quantity,UT.Weight,A.DateCompleted

) A
WHERE A.PeriodType = 'Monthly'


--Zero values
INSERT INTO #WIP
SELECT 
	[UserID] ,
	[Quantity] ,
	[Activity] ,
	[PeriodType] ,
	[Quantity] ,
	[WEIGHT] ,
	NULL ,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	2
FROM (SELECT UserTargetID, UserID,CASE WHEN ISNULL(ApptType,'') = '' THEN Activity ELSE ISNULL(Activity,'') + ' - ' + ISNULL(ApptType,'') END AS Activity, Quantity,Weight,PeriodType,ApptType FROM UserTargets) UT
WHERE PeriodType = 'Monthly'


INSERT INTO #TarTemp 
SELECT 
	ROW_NUMBER() OVER(ORDER BY USer) as [ROWNUM],
	[UserID],
	[User],
	[Activity],
	[PeriodType],
	[WEIGHT],
	CASE WHEN RANK1 <> 2 THEN  '' ELSE dbo.fnFormatNumber(ISNULL([Month1],0)) END,
	CASE WHEN RANK1 <> 2 THEN  '' ELSE dbo.fnFormatNumber(ISNULL([Month2],0)) END,
	CASE WHEN RANK1 <> 2  THEN  '' ELSE dbo.fnFormatNumber(ISNULL([Month3],0)) END,
	CASE WHEN RANK1 <> 2  THEN  '' ELSE dbo.fnFormatNumber(ISNULL([Month4],0)) END,
	CASE WHEN RANK1 <> 2  THEN  '' ELSE dbo.fnFormatNumber(ISNULL([Month5],0)) END,
	CASE WHEN RANK1 <> 2  THEN  '' ELSE dbo.fnFormatNumber(ISNULL([Month6],0)) END,
	CASE WHEN RANK1 <> 2  THEN  '' ELSE dbo.fnFormatNumber(ISNULL([Month7],0)) END,
	CASE WHEN RANK1 <> 2  THEN  '' ELSE dbo.fnFormatNumber(ISNULL([Month8],0)) END,
	CASE WHEN RANK1 <> 2  THEN  '' ELSE dbo.fnFormatNumber(ISNULL([Month9],0)) END,
	CASE WHEN RANK1 <> 2  THEN  '' ELSE dbo.fnFormatNumber(ISNULL([Month10],0)) END,
	CASE WHEN RANK1 <> 2  THEN  '' ELSE dbo.fnFormatNumber(ISNULL([Month11],0)) END,
	CASE WHEN RANK1 <> 2  THEN  '' ELSE dbo.fnFormatNumber(ISNULL([Month12],0)) END,
	
	CASE WHEN RANK1 <> 2  THEN  '' ELSE
	dbo.fnFormatNumber(ISNULL([Month1],0) + 
					   ISNULL([Month2],0) + 
					   ISNULL([Month3],0) + 
					   ISNULL([Month4],0) + 
					   ISNULL([Month5],0) + 
					   ISNULL([Month6],0) + 
					   ISNULL([Month7],0) + 
					   ISNULL([Month8],0) + 
					   ISNULL([Month9],0) + 
					   ISNULL([Month10],0) + 
					   ISNULL([Month11],0) + 
					   ISNULL([Month12],0)) END,
					   
	CASE WHEN RANK1 <> 2  THEN  '' ELSE CONVERT(VARCHAR(50),[Target]) END,
	
	CASE WHEN RANK1 <> 2  THEN  '' ELSE
	dbo.fnFormatNumber(ISNULL([Month1],0) + 
					   ISNULL([Month2],0) + 
					   ISNULL([Month3],0) + 
					   ISNULL([Month4],0) + 
					   ISNULL([Month5],0) + 
					   ISNULL([Month6],0) + 
					   ISNULL([Month7],0) + 
					   ISNULL([Month8],0) + 
					   ISNULL([Month9],0) + 
					   ISNULL([Month10],0) + 
					   ISNULL([Month11],0) + 
					   ISNULL([Month12],0) - [Target]) END
FROM 
(
	SELECT 
		U.[UserID] ,
		U.[User] COLLATE DATABASE_DEFAULT AS [User],
		[Activity]  COLLATE DATABASE_DEFAULT AS [Activity],
		[PeriodType]  COLLATE DATABASE_DEFAULT AS [PeriodType],
		[Target] * 12 AS [Target],
		[WEIGHT] ,
		CASE WHEN Activity = 'Gross Profit Percentage' THEN SUM(Month1)/COUNT(Month1) ELSE SUM(Month1) END AS [Month1] ,
		CASE WHEN Activity = 'Gross Profit Percentage' THEN SUM(Month2)/COUNT(Month2) ELSE SUM(Month2) END AS [Month2] ,
		CASE WHEN Activity = 'Gross Profit Percentage' THEN SUM(Month3)/COUNT(Month3) ELSE SUM(Month3) END AS [Month3] ,
		CASE WHEN Activity = 'Gross Profit Percentage' THEN SUM(Month4)/COUNT(Month4) ELSE SUM(Month4) END AS [Month4] ,
		CASE WHEN Activity = 'Gross Profit Percentage' THEN SUM(Month5)/COUNT(Month5) ELSE SUM(Month5) END AS [Month5] ,
		CASE WHEN Activity = 'Gross Profit Percentage' THEN SUM(Month6)/COUNT(Month6) ELSE SUM(Month6) END AS [Month6] ,
		CASE WHEN Activity = 'Gross Profit Percentage' THEN SUM(Month7)/COUNT(Month7) ELSE SUM(Month7) END AS [Month7] ,
		CASE WHEN Activity = 'Gross Profit Percentage' THEN SUM(Month8)/COUNT(Month8) ELSE SUM(Month8) END AS [Month8] ,
		CASE WHEN Activity = 'Gross Profit Percentage' THEN SUM(Month9)/COUNT(Month9) ELSE SUM(Month9) END AS [Month9] ,
		CASE WHEN Activity = 'Gross Profit Percentage' THEN SUM(Month10)/COUNT(Month10) ELSE SUM(Month10) END AS [Month10] ,
		CASE WHEN Activity = 'Gross Profit Percentage' THEN SUM(Month11)/COUNT(Month11) ELSE SUM(Month11) END AS [Month11] ,
		CASE WHEN Activity = 'Gross Profit Percentage' THEN SUM(Month12)/COUNT(Month12) ELSE SUM(Month12) END AS [Month12] ,
		[RANK1] 
	FROM #WIP A
	LEFT JOIN (SELECT UserId, isnull(Firstname, '') + ' ' + isnull(Surname,'') as [User] FROM Users) U 
		ON A.UserID = U.UserID
	GROUP BY 
		U.[UserID] ,
		[User] ,
		[Activity] ,
		[PeriodType] ,
		[Target] * 12,
		[WEIGHT] ,
		[RANK1] 
		
		
	UNION ALL

	--SELECT 
	--	UT.[UserID] ,
	--	[User] COLLATE DATABASE_DEFAULT AS [User],
	--	[Activity] COLLATE DATABASE_DEFAULT AS [Activity],
	--	[PeriodType] COLLATE DATABASE_DEFAULT AS [PeriodType],
	--	Quantity ,
	--	[WEIGHT] ,
	--	NULL ,
	--	NULL ,
	--	NULL ,
	--	NULL ,
	--	NULL ,
	--	NULL ,
	--	NULL ,
	--	NULL ,
	--	NULL ,
	--	NULL ,
	--	NULL ,
	--	NULL ,
	--	1 
	--FROM (SELECT UserTargetID, UserID,CASE WHEN ISNULL(ApptType,'') = '' THEN Activity ELSE ISNULL(Activity,'') + ' - ' + ISNULL(ApptType,'') END AS Activity, Quantity,Weight,PeriodType,ApptType FROM UserTargets) UT
	--LEFT JOIN (SELECT UserId, isnull(Firstname, '') + ' ' + isnull(Surname,'') as [User] FROM Users) U 
	--	ON UT.UserID = U.UserID
	--WHERE PeriodType = 'Monthly'
	--UNION ALL	
	
	SELECT DISTINCT
		NULL ,
		[User] COLLATE DATABASE_DEFAULT AS [User] ,
		'' ,
		'' ,
		NULL ,
		NULL ,
		NULL ,
		NULL ,
		NULL ,
		NULL ,
		NULL ,
		NULL ,
		NULL ,
		NULL ,
		NULL ,
		NULL ,
		NULL ,
		NULL ,
		1
	FROM (SELECT UserTargetID, UserID,CASE WHEN ISNULL(ApptType,'') = '' THEN Activity ELSE ISNULL(Activity,'') + ' - ' + ISNULL(ApptType,'') END AS Activity, Quantity,Weight,PeriodType,ApptType FROM UserTargets) UT
	LEFT JOIN (SELECT UserId, isnull(Firstname, '') + ' ' + isnull(Surname,'') as [User],default_customer FROM Users) U 
		ON UT.UserID = U.UserID
	WHERE PeriodType = 'Monthly'
) A
ORDER BY [User] , ISNULL(Activity,'') , RANK1

SELECT 
	ISNULL(S.StaffNum,'') as [Staff Number],
	ISNULL(S.StaffPicture,'') as [Staff Pic],
	ISNULL(LEFT(S.Firstname,1),'') + ISNULL(LEFT(S.Surname,1),'') as [Staff Initials],
	ISNULL(D.Value,'') as [Division],
	ISNULL(B.Value,'') as [Business Unit],
	ISNULL(POS.Value,'') as [Staff Position],
	T.*
FROM #TarTemp T
Left Join Users U
ON T.UserID = U.UserID
Left Join Staff S
ON U.StaffID = S.StaffId
Left Join Lookup D
ON S.Departmentid = D.LookupID
Left Join Lookup B
ON S.JobDepartment = B.LookupID
Left Join Lookup POS
ON S.position = POS.LookupID
Where  (@Activity is null or @Activity = '' 
OR CharIndex(',' + convert(varchar,Activity ) +',' ,  ',' + @Activity + ',') > 0)
AND (@UserIDString is null or @UserIDString = '' 
OR CharIndex(',' + convert(varchar,T.UserID ) +',' ,  ',' + @UserIDString + ',') > 0)



SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO