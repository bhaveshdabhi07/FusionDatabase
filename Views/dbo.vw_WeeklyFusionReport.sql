SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE View [dbo].[vw_WeeklyFusionReport]
as

select  TOP 100 PERCENT

Email as [Sent To],
SentDate as [Sent Date],


Case 
	When DebtorOrCreditor ='LRA' Then 'Future Leave Report'
	When DebtorOrCreditor ='LRP' Then 'Pending Leave Report'
	When DebtorOrCreditor ='E' Then 'Claims Application'
	When DebtorOrCreditor ='ER' Then 'Pending Claim Report'
	When DebtorOrCreditor ='PUN' Then 'Project Update Notification'
	When DebtorOrCreditor ='TMD' Then 'Timesheet Declined' 
	When DebtorOrCreditor ='JSI' Then 'Job Card Report' 
	When DebtorOrCreditor ='LP' Then 'Last Posted Report' 
	When DebtorOrCreditor ='UPR' Then 'Unauthorised Time Report' 
	When DebtorOrCreditor ='ULR' Then 'Login Report' 
	When DebtorOrCreditor ='UUR' Then 'User Report' 
	When DebtorOrCreditor ='LAA' Then 'Leave Approved' 
	When DebtorOrCreditor ='L' Then 'Leave Application' 
	When DebtorOrCreditor ='LDD' Then 'Leave Declined' 
	When DebtorOrCreditor ='LGG' Then 'Leave Logged' 
	When DebtorOrCreditor ='LCC' Then 'Leave Applied' 
	When DebtorOrCreditor ='Rem' Then 'Timesheet Capture Reminder' 
	When DebtorOrCreditor ='ST' Then 'Client Statement'
	When DebtorOrCreditor ='JBR' Then 'Job Billing Report'
	When DebtorOrCreditor ='JSR' Then 'Job Overdue Report'
	When DebtorOrCreditor ='JOR' Then 'Job Overdue Report'
End as [Report Name]
from AccEmailLog 

where SentDate  >= DATEADD(day,-7, GETDATE())
order by SentDate asc
GO