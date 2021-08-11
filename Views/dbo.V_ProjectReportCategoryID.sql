SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_ProjectReportCategoryID]
AS
SELECT * FROM (
	SELECT TOP 100 PERCENT LookupID, Value 
	FROM Lookup 
	Where Class like 'glreportcategory' 
	Order by Value
) as outerquery
GO