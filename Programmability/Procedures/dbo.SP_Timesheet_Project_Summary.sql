SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Timesheet_Project_Summary] 
(
@UserID INT,
@IsActiveCheck bit
) AS
--Created by : Bhavesh Dabhi
--Created date : 2020/04/01 09:30
--Last modified by : 
--Last modified : 
--Comments : 

select 
ProjectID,
ProjectName,
Convert(float,(IsNULL(BudgetedTime,0))) as  BudgetedTime, 
Convert(float,Totalhours) as Totalhours,
Convert(float,(Case when Convert(float,(IsNULL(BudgetedTime,0))) = 0 then 0 ELSE (BudgetedTime-Totalhours) end)) as Remaininghours,
Convert(float,(Case when Convert(float,(IsNULL(BudgetedTime,0))) = 0 then 0 ELSE ((Totalhours/BudgetedTime)*100) end)) as Timeused
from 
(SELECT DISTINCT 
P.ProjectID,
CASE 1 
WHEN 1 THEN P.ProjectName 
WHEN 2 THEN P.ProjectNum 
WHEN 3 THEN isnull(P.ProjectNum+ '-','')+ isnull(P.ProjectName,'') 
WHEN 4 THEN CONVERT(varchar, P.ProjectID)+ '-'+ isnull(P.ProjectName,'') END as ProjectName,
SUM(M.EstHours) as BudgetedTime,
SUM(ISNULL(TM.HoursDone, 0)) as Totalhours
 FROM Projects P
LEFT JOIN (SELECT ModuleID, ProjectID,ModuleName,EstHours FROM Modules) M
ON P.ProjectID = M.ProjectID
JOIN (select T.ProjectID,d.ForUserId,HoursDone from Timesheet t
join DevAppointment d
on t.DevApptID=d.DevApptID) TM on P.ProjectID = TM.ProjectID
WHERE TM.ForUserId = @UserID
AND
(
	(@IsActiveCheck = 1 AND (P.IsInActive !=1 or P.IsInActive is null) )
	OR
	(@IsActiveCheck = 0)
)
group by P.ProjectID,ProjectName) d 
order by ProjectName
GO