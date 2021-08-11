SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_ProjectBillingStatus]

AS
SELECT * FROM (
	SELECT LookupID, [Value] as Val 
	FROM Lookup 	
	WHERE Class LIKE 'Billing Status'

	UNION ALL SELECT 0, 'Billable' 

	UNION ALL SELECT 1, 'Non-Billable' 

	UNION ALL SELECT 2, 'In Progress' 

	UNION ALL SELECT 3, 'Overtime' 

	UNION ALL SELECT 4, 'Non-Billable, No Cost' 
	
) as outerquery
GO