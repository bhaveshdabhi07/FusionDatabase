SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE View [dbo].[RPT_MachineDetails_Company] as

	SELECT
		COUNT(*) AS [QTY Machines],
		E.Company AS [Company],
		AccS.StockCode AS [Stock Code],
		AccS.StockDescription AS [Stock Description]
	FROM MachineDetails MD
	LEFT JOIN Entity E ON E.EntityID = MD.EntityID
	LEFT JOIN AccStock AccS ON AccS.StockID = MD.StockID
	WHERE StockCode IS NOT NULL
	GROUP BY Company, [StockCode], StockDescription

GO