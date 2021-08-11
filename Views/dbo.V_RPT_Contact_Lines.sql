SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_RPT_Contact_Lines]
AS
SELECT [Stock Code] as [Code], [Description], QTY, Duration as [Period], [Price Ex.] as [Rate], Discount, [Total Incl.], [Start] as [Date Out],
	[StartTime] as [Time Out],ISNULL(RetrunQty,0) as [QTY Returned], Qty - ISNULL(RetrunQty,0) as [Still Out], [Contract Number], Company, Contact, 
	[Start Month], [Start Year], [Comments] 
FROM	(
	--Select Main items
	SELECT DISTINCT convert(varchar,CED.lineid) + 'M'  as [LineID],
	convert(varchar,R.StartDate,111) as [Start], convert(varchar,R.Enddate,111) as [End],
	convert(varchar,R.StartDate,108) as [StartTime], convert(varchar,R.Enddate,108) as [EndTime],
	Convert(varchar,R.Duration) + ' ' + Case R.RentalPeriodType WHEN 1 THEN 'Hours' WHEN 2 THEN 'Days' WHEN 3 then 'Nights' WHEN 4 then 'Weeks' WHEN 5 THEN 'Months' WHEN 6 THEN 'Flat' END as [Duration],
	GroupName as [Group],ProjectName as [Project],StockCode as [Stock Code], StockDescription as [Description], CED.Comments, E.Company as [Supplier],
	CED.Qty,convert(varchar,Cast(isnull(DiscPerc,0) as money),1) + '%' as [Discount],
	dbo.fnFormatNumber(CostPriceEx ) as [Cost Ex.],
	dbo.fnFormatNumber(PriceEx ) as [Price Ex.], 
	dbo.fnFormatNumber(PriceEx * (CED.TAX /100 + 1)) as [Price Incl.],
	dbo.fnFormatNumber(PriceEx * CED.Qty * (CED.TAX /100 + 1) ) as [Total Incl.],
	Rank, -1000 as [Rank2], 0 as [IsComponent],
	CED.LineID as ItemID,
	CR.Qty as [RetrunQty],
	P.ProjectNum as [Contract Number],
	PE.Company,
	ISNULL(EC.FirstName, '') + ' ' + ISNULL(EC.Surname, '') as [Contact],
	DATEPART(MONTH, R.StartDate) as [Start Month],
	YEAR(R.StartDate) as [Start Year]
	FROM CONTRACT_DETAIL CED		
	LEFT JOIN Rental R
	ON CED.RentalLineID = R.RentalID AND R.DocType = 'Contract'
	LEFT JOIN (SELECT Entityid, Company FROM Entity) E 
	ON CED.SupplierID = E.Entityid
	LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum, EntityID, EntityContactID FROM Projects) P
	ON CED.DocID = P.projectID
	LEFT JOIN Entity PE ON PE.EntityID = P.EntityID
	LEFT JOIN EntityContact EC ON EC.EntityContactID = P.EntityContactID 
	LEFT JOIN (SELECT StockID, ProjectID, LineID, SUM(Qty) as [Qty] FROM AccStockControl WHERE DocType = 'Stock Take' GROUP BY StockID, ProjectID, LineID) CR
	ON CR.StockID = CED.StockID AND CR.ProjectID = CED.DocID AND CR.LineID = CED.LineID 
	where isnull(ComponentOfLineID,0)  = 0
	AND isnull(CED.RentalLineID,0) > 0 	
	
	UNION ALL
	
	--Select component items
	SELECT DISTINCT convert(varchar,CED.lineid) + 'C'  as [LineID],
	convert(varchar,R.StartDate,111) as [Start], convert(varchar,R.Enddate,111) as [End],
	convert(varchar,R.StartDate,108) as [StartTime], convert(varchar,R.Enddate,108) as [EndTime],
	Convert(varchar,R.Duration) + ' ' + Case R.RentalPeriodType WHEN 1 THEN 'Hours' WHEN 2 THEN 'Days' WHEN 3 then 'Nights' WHEN 4 then 'Weeks' WHEN 5 THEN 'Months' WHEN 6 THEN 'Flat' END as [Duration],
	Null as [Group],null as [Project], '-    ' + StockCode as [Stock Code], '-    ' + StockDescription as [Description], CED.Comments,E.Company as [Supplier],
	CED.Qty,convert(varchar,Cast(isnull(DiscPerc,0) as money),1) + '%' as [Discount],
	dbo.fnFormatNumber(CostPriceEx ) as [Cost Ex.],
	dbo.fnFormatNumber(PriceEx ) as [Price Ex.], 
	dbo.fnFormatNumber(PriceEx * (CED.TAX /100 + 1)) as [Price Incl.],
	dbo.fnFormatNumber(PriceEx * CED.Qty * (CED.TAX /100 + 1)) as [Total Incl.], 
	(SELECT Top 1 Rank From CONTRACT_DETAIL Where LineID = CED.ComponentOfLineID) ,Rank as [Rank2], 1 as [IsComponent],
	ComponentOfLineID,
	CR.Qty,
	P.ProjectNum as [Contract Number],
	PE.Company,
	ISNULL(EC.FirstName, '') + ' ' + ISNULL(EC.Surname, '') as [Contact],
	DATEPART(MONTH, R.StartDate) as [Start Month],
	YEAR(R.StartDate) as [Start Year]
	FROM CONTRACT_DETAIL CED
	LEFT JOIN (SELECT * FROM Rental) R
	ON CED.RentalLineID = R.RentalID AND R.DocType = 'Contract'
	LEFT JOIN (SELECT Entityid, Company FROM Entity) E 	
	ON CED.SupplierID = E.Entityid
	LEFT JOIN (SELECT StockID, ProjectID, SUM(Qty) as [Qty] FROM AccStockControl WHERE DocType = 'Stock Take' GROUP BY StockID, ProjectID) CR
	ON CR.StockID = CED.StockID AND CR.ProjectID = CED.DocID 
	LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum, EntityID, EntityContactID FROM Projects) P
	ON CED.DocID = P.projectID
	LEFT JOIN Entity PE ON PE.EntityID = P.EntityID
	LEFT JOIN EntityContact EC ON EC.EntityContactID = P.EntityContactID
	where isnull(ComponentOfLineID,0)  > 0
	AND (isnull(CED.RentalLineID,0) > 0 OR CED.ComponentOfLineID in (SELECT LineID FROM Contract_Detail where isnull(RentalLineID,0) > 0))
	) A
	
GO