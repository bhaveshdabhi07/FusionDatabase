SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Timesheet_Workcode_Summary] (@StaffID INT,@UserID INT,@IsActiveCheck bit,@Type int,@ModuleIDs nvarchar(max)) AS
--Created by : Mubin Saiyed
--Created date : 2019/06/12 15:35
SELECT 
T.ProjectID,
T.ModuleID,
Convert(float,SUM(IIF(isnull(T.NeedInvoice,isnull(P.BillingStatusID,0)) = 0,isnull(T.HoursDone,0),0))) BillableHours,
Convert(float,SUM(ISNULL(HoursDone, 0))) TotalHours into #TimesheetHours FROM Timesheet T 
JOIN DevAppointment da on T.DevApptID = da.DevApptID 
JOIN Modules M on M.ModuleID=T.ModuleID 
JOIN Projects P on P.ProjectID=M.ProjectID
WHERE da.ForUserId=@UserID and (CharIndex(',' + convert(varchar,T.ModuleID ) +',' ,  ',' + @ModuleIDs + ',') > 0)
Group By T.ProjectID,T.ModuleID

Declare @EnableTimesheet bit=(select Top 1 Cast(SettingValue as bit) from SystemSetting where SettingName='ENABLE_BILLABLE')

select 
ProjectID,
ProjectName,
WorkCodeName,
Convert(float,(IsNULL(BudgetedTime,0))) as  BudgetedTime, 
Totalhours,
Billablehours,
(Case
when Convert(float,(IsNULL(BudgetedTime,0))) = 0 then 0
 ELSE (BudgetedTime-IIF(@EnableTimesheet=1,Billablehours,Totalhours)) end) as Remaininghours,
 (Case
when Convert(float,(IsNULL(BudgetedTime,0))) = 0 then 0
 ELSE ((IIF(@EnableTimesheet=1,Billablehours,Totalhours)/BudgetedTime)*100) end) as Timeused
from 
(SELECT DISTINCT 
	P.ProjectID,
	CASE 1 
	WHEN 1 THEN P.ProjectName 
	WHEN 2 THEN P.ProjectNum 
	WHEN 3 THEN isnull(P.ProjectNum+ '-','')+ isnull(P.ProjectName,'') 
	WHEN 4 THEN CONVERT(varchar, P.ProjectID)+ '-'+ isnull(P.ProjectName,'') END as ProjectName,
	M.ModuleName as WorkCodeName,
	M.EstHours as BudgetedTime,
	th.TotalHours,
	th.BillableHours
	 FROM Projects P
	LEFT JOIN (SELECT ModuleID, ProjectID,ModuleName,EstHours FROM Modules where CharIndex(',' + convert(varchar,ModuleID ) +',' ,  ',' + @ModuleIDs + ',') > 0) M
	ON P.ProjectID = M.ProjectID
	LEFT JOIN (SELECT ModuleID, StaffID, StartDate, EndDate FROM ModuleAssignees WHERE StaffID = @StaffID  and CharIndex(',' + convert(varchar,ModuleID ) +',' ,  ',' + @ModuleIDs + ',') > 0) MA
	ON M.ModuleID = MA.ModuleID
	JOIN (select T.ProjectID,d.ForUserId from Timesheet t
	join DevAppointment d
	on t.DevApptID=d.DevApptID) TM on P.ProjectID = TM.ProjectID
	join #TimesheetHours th
	on th.ProjectID=P.ProjectID and th.ModuleID=M.ModuleID
	WHERE
	(
		TM.ForUserId = @UserID and MA.StaffID=@StaffID
	)
	AND
	(
		(@IsActiveCheck = 1 AND (P.IsInActive !=1 or P.IsInActive is null) )
		OR
		(@IsActiveCheck = 0)
	)
) d 
order by ProjectName,WorkCodeName
GO