SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Timesheet_Data_Dump]
(
	@FromDate Datetime,
	@ToDate datetime
)
AS

-------------------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	2021-06-30
--Modified By	:	
--Modified Date	:	
--Comments		:	
-------------------------------------------

----TestParams
--DECLARE @FromDate Datetime = '2021-06-01'
--DECLARE @ToDate Datetime = '2021-06-30'

SET @ToDate = DateAdd(day,1,@ToDate)

Select
	ISNULL(S.StaffNum,'') as [Staff No.],
	ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,'') as [Staff Name],
	CASE WHEN S.ispermanent = 1 THEN 'Permanent' 
		WHEN S.IsContractor = 1 THEN 'Contractor'
		WHEN S.IsOther = 1 THEN 'Other' END as [Staff Type],
	D.Value AS [Division],
	JD.Value as [Business Unit],
	P.ProjectName AS [Project Name],
	M.ModuleName as [Work Code],
	CAST(T.TimesheetDate as date) as [Date Captured],
	T.HoursDone as [Hours],
	TS.Value as [Timesheet Status],
	BS.Value AS [Billing Status]
From Timesheet T
LEft Join DevAppointment DA
ON T.DevApptID = DA.DevApptID
Left Join Modules M
ON T.ModuleID = M.ModuleID
Left Join Projects P
ON T.ProjectID = P.ProjectID
Left Join Users U
ON T.DeveloperID = U.UserID
Left Join Staff S
ON U.StaffID = S.StaffID
Left Join Lookup D
ON S.Departmentid = D.LookupID
Left Join Lookup JD
ON S.JobDepartment = JD.LookupID
Left Join Lookup TS
ON DA.DevApptStatus = TS.LookupID
Left Join (SELECT LookupID, Value FROM Lookup WHERE Class LIKE 'Billing Status' 
			UNION ALL SELECT 0, 'Billable'  
			UNION ALL SELECT 1, 'Non-Billable'  
			UNION ALL SELECT 2, 'In Progress'  
			UNION ALL SELECT 3, 'Overtime'  
			UNION ALL SELECT 4, 'Non-Billable, No Cost') BS
ON T.NeedInvoice = BS.LookupID
Where T.TimesheetDate BETWEEN @FromDate AND @ToDate
Order By S.StaffNum
GO