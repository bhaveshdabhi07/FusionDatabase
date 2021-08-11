SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE VIEW [dbo].[v_LeadPieGraph]
AS
SELECT 
	LK.Value AS [Status]
	,DATENAME(MONTH, L.DateCreated) as [Month]
	,DATEPART(YEAR, L.DateCreated) as [Year]
	,L.DateCreated AS [DateCreated]
	,Amount
FROM Lead L
LEFT JOIN Lookup LK ON L.LeadStatus = LK.LookupID
WHERE ISNULL(LK.Value, '') <> '' 
AND ISNULL(L.DateCreated, '') <> ''


GO