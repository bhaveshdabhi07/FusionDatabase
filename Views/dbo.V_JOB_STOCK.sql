SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO






CREATE VIEW [dbo].[V_JOB_STOCK]
AS
SELECT LineID, [Group],ProjectID,Project,StockID, [StockCode], [Description], [Comments], [Supplier],SupplierID, Qty, [Markup], Discount, [CostEx], [PriceEx], [PriceIncl]
FROM (
--Select Main items
SELECT convert(varchar,lineid) + 'M'  as [LineID]
	,GroupName as [Group]
	,P.ProjectID as [ProjectID]
	, ProjectName as [Project]
	,StockID
	,StockCode as [StockCode]
	,StockDescription as [Description]
	,Comments
	,Company as [Supplier]
	,SupplierID
	,Qty
	,convert(varchar,Cast(isnull(MarkupPerc,0) as money)) + '%' as [Markup]
	,convert(varchar,Cast(isnull(DiscPerc,0) as money)) + '%' as [Discount]
	,convert(varchar,cast(CostPriceEx as money)) as [CostEx]
	,convert(varchar,cast(PriceEx as money)) as [PriceEx]
	,convert(varchar,(cast(PriceEx as money)) * (TAX /100 + 1)) as [PriceIncl]
	,Rank
	, -1000 as [Rank2]
FROM Job_Stock  CED
LEFT JOIN (SELECT Entityid, Company FROM Entity) E
ON CED.SupplierID = E.Entityid
LEFT JOIN (SELECT ProjectID, ProjectName FROM Projects) P
ON CED.ProjectID = P.projectID
where isnull(ComponentOfLineID,0)  = 0

UNION ALL

--Select component items
SELECT convert(varchar,lineid) + 'C'  as [LineID]
	,Null as [Group]
	,ProjectID as [ProjectID]
	, null as [Project]
	,StockID
	, '-    ' + StockCode as [StockCode]
	, '-    ' + StockDescription as [Description]
	,Comments
	,Company as [Supplier]
	,SupplierID
	,Qty
	,convert(varchar,Cast(isnull(MarkupPerc,0) as money)) + '%' as [Markup]
	,convert(varchar,Cast(isnull(DiscPerc,0) as money)) + '%' as [Discount]
	,convert(varchar,cast(CostPriceEx as money)) as [CostEx]
	,convert(varchar,cast(PriceEx as money)) as [PriceEx]
	,convert(varchar,(cast(PriceEx as money)) * (TAX /100 + 1)) as [PriceIncl]
	,(SELECT Top 1 Rank From Job_Stock Where LineID = CED.ComponentOfLineID)
	,Rank as [Rank2]
FROM job_stock CED
LEFT JOIN (SELECT Entityid, Company FROM Entity) E
ON CED.SupplierID = E.Entityid
where isnull(ComponentOfLineID,0)  > 0
) A






GO