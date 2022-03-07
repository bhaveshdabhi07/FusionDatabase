SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetWidgetProjectByBudget] (
@BillingStatus varchar(50),
@ProjectIDs nvarchar(max)
)
AS

--------------------------------------------------------------
--Created By:	Freddy Schlechter
--Created Date: 2020-04-21

BEGIN
	Select
		P.ProjectID,
		P.ProjectName as [ProjectName],
		ISNULL(SUM(T.HoursDone),0) as [Hours],
		ISNULL(SUM(M.EstHours),0) AS [BudgetHours],
		ISNULL(L.Value,'Not Defined') as [BillingStatus]
	From Projects P
		Left Join Timesheet T
			ON P.ProjectID = T.ProjectID
		Left Join Modules M
			ON P.ProjectID = M.ProjectID
		Left Join (SELECT LookupID, Value FROM Lookup WHERE Class LIKE 'Billing Status' 
					UNION ALL SELECT 0 AS [LookupID], 'Billable' AS [Value]
					UNION ALL SELECT 1 AS [LookupID], 'Non-Billable' AS [Value]  
					UNION ALL SELECT 2 AS [LookupID], 'In Progress' AS [Value]  
					UNION ALL SELECT 3 AS [LookupID], 'Overtime' AS [Value] 
					UNION ALL SELECT 4 AS [LookupID], 'Non-Billable, No Cost' AS [Value]) L
			ON T.NeedInvoice = L.LookupID
		Left Join Users U
			ON T.DeveloperID = U.UserID
		Left Join Staff S
			ON U.StaffID = S.StaffID
		Left Join ProjectState PS
			ON P.ProjectStateID = PS.ProjectStateID
	Where ISNULL(P.isJob,0) = 0 AND ISNULL(PS.ProjectState,'') NOT LIKE '%Inactive%'
	AND ISNULL(T.HoursDone,M.EstHours) > 0
	AND L.Value = @BillingStatus
	AND (@ProjectIDs IS NULL OR CharIndex(',' + convert(varchar,P.ProjectID) +',' ,  ',' + @ProjectIDs + ',') > 0)
	Group By P.ProjectID,P.ProjectName,L.Value
	Order By SUM(M.EstHours) DESC
END
GO