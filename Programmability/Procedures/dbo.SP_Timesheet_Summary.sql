SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Timesheet_Summary] (@StaffID INT,@UserID INT,@IsActiveCheck bit,@Type int,@ModuleIDs nvarchar(max)) AS
--Created by : Mubin Said
--Created date : 2018/03/15 14:38
select 
ProjectID,
ProjectName,
Convert(float,(IsNULL(BudgetedTime,0))) as  BudgetedTime, 
Totalhours,
(Case
when Convert(float,(IsNULL(BudgetedTime,0))) = 0 then 0
 ELSE (BudgetedTime-Totalhours) end) as Remaininghours,
 (Case
when Convert(float,(IsNULL(BudgetedTime,0))) = 0 then 0
 ELSE ((Totalhours/BudgetedTime)*100) end) as Timeused
from 
(SELECT DISTINCT 
P.ProjectID,
CASE 1 
WHEN 1 THEN P.ProjectName 
WHEN 2 THEN P.ProjectNum 
WHEN 3 THEN isnull(P.ProjectNum+ '-','')+ isnull(P.ProjectName,'') 
WHEN 4 THEN CONVERT(varchar, P.ProjectID)+ '-'+ isnull(P.ProjectName,'') END as ProjectName,
P.HoursSpent as BudgetedTime,
[dbo].FN_Color_Time_Summary_Per_Project(P.ProjectID) as Totalhours
 FROM Projects P
 JOIN (SELECT ModuleID, ProjectID,ModuleName FROM Modules where CharIndex(',' + convert(varchar,ModuleID ) +',' ,  ',' + @ModuleIDs + ',') > 0) M
ON P.ProjectID = M.ProjectID
 JOIN (SELECT ModuleID, StaffID, StartDate, EndDate FROM ModuleAssignees WHERE StaffID = @StaffID and CharIndex(',' + convert(varchar,ModuleID ) +',' ,  ',' + @ModuleIDs + ',') > 0) MA
ON M.ModuleID = MA.ModuleID
JOIN (select T.ProjectID,d.ForUserId from Timesheet t
join DevAppointment d
on t.DevApptID=d.DevApptID) TM on P.ProjectID = TM.ProjectID
WHERE
(
	 TM.ForUserId=@UserID and MA.StaffID=@StaffID
)
AND
(
	(@IsActiveCheck = 1 AND (P.IsInActive !=1 or P.IsInActive is null) )
	OR
	(@IsActiveCheck = 0)
)
) d 
order by ProjectName
GO