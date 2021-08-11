SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE VIEW [dbo].[v_QuotePieGraph]
AS
SELECT 
	DocStatus
	,[Total Ex. VAT] AS TotalExVat
	,DATENAME(MONTH, DateCreated) as [Month]
	/*,DATEPART(MONTH, DateCreated) as [MonthPart]*/
	,DATEPART(YEAR, DateCreated) as [Year]
	,DateCreated
FROM COST_ESTIMATE_MASTER CM
LEFT JOIN (SELECT DocID, CONVERT(MONEY,SUM(ROUND(PriceEx * Qty * ((100 - ISNULL(Discperc,0) )/100),2))) AS [Total Ex. VAT] FROM COST_ESTIMATE_DETAIL Group by DocID) CD ON CD.DocID = CM.DocID


GO