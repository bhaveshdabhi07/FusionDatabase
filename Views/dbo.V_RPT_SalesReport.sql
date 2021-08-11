SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_RPT_SalesReport]
AS

SELECT [Document Type], [Project ID], [Line ID], [Doc ID],[Stock Code], [Stock Description], [Price Excl Vat]


FROM
(
	SELECT DISTINCT
		'Quote' AS [Document Type],
		[Rank],
		--ProjectID AS [Project ID],
		CEM.ProjectID AS [Project ID],
		CED.LineID AS [Line ID],
		CED.DocID AS [Doc ID],
		CED.StockCode AS [Stock Code],
		CED.StockDescription AS [Stock Description],
		CED.PriceEx AS [Price Excl Vat]
	FROM Cost_Estimate_Detail CED
	LEFT JOIN (SELECT * FROM Cost_Estimate_Master)CEM ON CEM.DocID = CED.DocID
	
	
	UNION ALL
	
	SELECT DISTINCT
		'Invoice' AS [Document Type],
		'' AS [Rank],
		--DD.ProjectID AS [Project ID],
		DM.ProjectID AS [Project ID],
		DD.LineID AS [Line ID],
		DD.DocID AS [Doc ID],
		DD.StockCode AS [Stock Code],
		DD.StockDescription AS [Stock Description],
		DD.PriceEx AS [Price Excl Vat]
	FROM Debtor_Detail DD
	LEFT JOIN (SELECT DocID, ProjectID FROM Debtor_Master)DM ON DM.DocID = DD.DocID
)X

GO