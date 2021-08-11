SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE VIEW [dbo].[V_Stock_Rpt]
AS
SELECT  
	ST.Value as [Type],
	SST.Value as [Sub Type],
	STK.StockCode as [Stock Code], 
	STK.StockDescription as [Stock Description],
	LU.Value as [Unit],
	[Price Category],
	dbo.fnFormatNumber(
	sum(isnull([Qty In Container],0))
	-
	(sum(isnull(SO.Qty,0)) - sum(isnull(DN.Qty,0))) 
	-
	sum(CASE WHEN isnull(MC.RaisedByDocType,'') ='Sales Order' then  0 ELSE isnull(MC.Qty,0) END) 
	)as [Total In Store],
	dbo.fnFormatNumber([CostPriceEx]) as [Cost Price],
	dbo.fnFormatNumber([CostPriceEx] * (
	sum(isnull([Qty In Container],0))
	-
	(sum(isnull(SO.Qty,0)) - sum(isnull(DN.Qty,0))) 
	-
	sum(CASE WHEN isnull(MC.RaisedByDocType,'') ='Sales Order' then  0 ELSE isnull(MC.Qty,0) END)  
	)) as [Total Value]

FROM  AccStock STK
CROSS JOIN (
	SELECT 
		* 
	FROM LinkLookup where class like 'StockContainer'
) LL
LEFT JOIN (SELECT * FROM Lookup) LU
ON STK.SoldBy = LU.LookupID
LEFT JOIN (SELECT * FROM Lookup where class like 'StockType') ST
ON STK.StockType= ST.Lookupid
LEFT JOIN (SELECT * FROM LinkLookup where class like 'StockSubType') SST
ON STK.SubTypeID = SST.LinkLookupid
LEFT JOIN (
	SELECT 
		StockID
		,ContainerID
		,sum(Qty * Ratio) as [Qty In Container] 
	FROM AccStockControl 
	WHERE AdjustDate <= GETDATE()  
	Group by StockID,ContainerID
) SC
ON STK.StockID = SC.StockID AND LL.LinkLookupID = SC.ContainerID
LEFT JOIN (
	SELECT 
		StockID
		, ContainerID
		, Sum(DD.Qty * isnull(DDM.Qty,1)) as [Qty] 
	FROM DEBTOR_DETAIL DD
    LEFT JOIN (
		SELECT 
			DOCID
			, DocType
			, DateCompleted 
		FROM DEBTOR_MASTER 
		where DocStatus <> 'Rejected'
	) DM
	ON DD.DocID = DM.DocID
    LEFT JOIN (
		SELECT 
			LineID
			, Qty 
		FROM DEBTOR_DETAIL
	) DDM
    ON DD.ComponentOfLineID = DDM.LineID
    WHERE DM.DocType = 'Sales Order'
    AND DM.DateCompleted <= GETDATE()
    Group by StockID, ContainerID 
) SO
ON STK.StockID = SO.StockID 
AND LL.LinkLookupID = SO.ContainerID    
LEFT JOIN (
	SELECT 
		StockID
		, ContainerID
		, Sum(DD.Qty * isnull(DDM.Qty,1)) as [Qty] 
	FROM DEBTOR_DETAIL DD
    LEFT JOIN (
		SELECT 
			DOCID
			, DocType
			, DateCompleted 
		FROM DEBTOR_MASTER where DocStatus <> 'Rejected'
	) DM
    ON DD.DocID = DM.DocID
    LEFT JOIN (
		SELECT 
			LineID
			, Qty 
		FROM DEBTOR_DETAIL
	) DDM
    ON DD.ComponentOfLineID = DDM.LineID
    WHERE DM.DocType = 'Dispatch Note'
    AND DM.DateCompleted <= GETDATE()
    Group by StockID, ContainerID 
) DN
ON STK.StockID = DN.StockID 
AND LL.LinkLookupID = DN.ContainerID    
LEFT JOIN (
	SELECT 
		StockID
		, ContainerID
		, Sum(Qty) as [Qty] 
	FROM CREDITOR_DETAIL CD
	LEFT JOIN (
		SELECT 
			DOCID
			,DocType
			,DateCompleted 
		FROM CREDITOR_MASTER 
		where DocStatus <> 'Rejected'
	) CM
	ON CD.DocID = CM.DocID
	WHERE CM.DocType = 'Purchase Order'
	AND CM.DateCompleted <= GETDATE()
	Group by StockID, ContainerID 
) PO
ON STK.StockID = PO.StockID 
AND LL.LinkLookupID = PO.ContainerID    
LEFT JOIN (
	SELECT 
		StockID
		,ContainerID
		,Sum(Qty) as [Qty] 
	FROM CREDITOR_DETAIL CD
    LEFT JOIN (
		SELECT 
			DOCID
			,DocType
			,DateCompleted 
		FROM CREDITOR_MASTER 
		where DocStatus <> 'Rejected'
	) CM
    ON CD.DocID = CM.DocID
    WHERE CM.DocType = 'Goods Received Note'
    AND CM.DateCompleted <= GETDATE()
    Group by StockID, ContainerID 
) GRN
ON STK.StockID = GRN.StockID 
AND LL.LinkLookupID = GRN.ContainerID 
 
LEFT JOIN (
	SELECT 
		MD.StockID
		,MD.ContainerID
		,Sum(MD.Qty) as [Qty]
		,MM.RaisedByDocType 
	FROM AccMANUFACTURE_DETAIL MD
    LEFT JOIN (
		SELECT 
			DocID
			,IsComplete
			,RaisedByDocType 
			,DateCompleted 
		FROM AccMANUFACTURE
	) MM
    ON MD.DocID = MM.DocID
    WHERE isnull(MM.IsComplete,0) = 0 
    AND MM.DateCompleted <= GETDATE()
    Group by MD.StockID, MD.ContainerID, MM.RaisedByDocType
) MC
ON STK.StockID = MC.StockID 
AND LL.LinkLookupID = MC.ContainerID
LEFT JOIN (
	SELECT 
		MO.StockID
		,MO.ContainerID
		,sum(MO.Qty) as [Qty]
		,MM.RaisedByDocType 
	FROM AccMANUFACTURE_Output MO
	LEFT JOIN (
		SELECT 
			DocID
			,IsComplete
			,RaisedByDocType 
		FROM AccMANUFACTURE
	) MM
	ON MO.DocID = MM.DocID
	WHERE isnull(MM.IsComplete,0) = 0 
	Group by MO.StockID, MO.ContainerID,MM.RaisedByDocType
) MO
ON STK.StockID = MO.StockID 
AND LL.LinkLookupID = MO.ContainerID
LEFT JOIN (
	SELECT 
		StockID
		, DivisionID
		, PriceCategoryID
		, max( CostPriceEx) as [CostPriceEx]
		, max(SellingPriceEx) as [SellingPriceEx] 
	FROM AccStockPrice 
	WHERE GETDATE() between ValidFrom AND ValidTo 
	GROUP BY  StockID, DivisionID, PriceCategoryID
) ASP
ON STK.StockID = ASP.StockID 
AND  ASP.DivisionID = LL.LinkedTo
LEFT JOIN (
	SELECT LookupID, Value as [Price Category] FROM Lookup WHERE Class LIKE 'PriceCategory'
) LP ON LP.LookupID = ASP.PriceCategoryID

 WHERE  (isnull(Stk.IsTangible,0) = 1) AND ISNULL([CostPriceEx],0) <> 0

GROUP BY STK.StockId, ST.Value, SST.Value, STK.StockCode, STK.StockDescription, LU.Value,[CostPriceEx],[Price Category]

GO