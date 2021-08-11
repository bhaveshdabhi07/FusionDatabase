SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_ProjectTimesheetBillingFormat]

AS
SELECT * FROM (
	SELECT  0 as Id, 'Show full details' as Val
	UNION ALL  
	
	SELECT 1, 'Hide user comments' 
	UNION ALL 
	
	SELECT 2, 'Hide all timesheet details'	
) as outerquery
GO