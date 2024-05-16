SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Timesheet_Project_Summary] 
(
@UserID INT
) AS
--Created by		: Bhavesh Dabhi
--Created date		: 2024/05/08
--Last modified by	: 
--Last modified		: 
--Comments			: 

declare @ProjectDisplay varchar(100) = (select SettingValue from SystemSetting where SettingName = 'PROJECT_DISPLAY')

select 
ProjectID,
ProjectName,
Convert(float,(IsNULL(BudgetedTime,0))) as  BudgetedTime, 
Convert(float,Totalhours) as Totalhours,
Convert(float,(Case when Convert(float,(IsNULL(BudgetedTime,0))) = 0 then 0 ELSE (BudgetedTime-Totalhours) end)) as Remaininghours,
Convert(float,(Case when Convert(float,(IsNULL(BudgetedTime,0))) = 0 then 0 ELSE ((Totalhours/BudgetedTime)*100) end)) as Timeused
from 
(SELECT 
P.ProjectID,
(CASE @ProjectDisplay 
WHEN 'PROJECT_NAME' THEN P.ProjectName 
WHEN 'PROJECT_CODE' THEN P.ProjectNum 
WHEN 'PROJECT_CODE_PROJECT_NAME' THEN isnull(P.ProjectNum+ '-','')+ isnull(P.ProjectName,'') 
WHEN 'PROJECT_ID_PROJECT_NAME' THEN CONVERT(varchar, P.ProjectID)+ '-'+ isnull(P.ProjectName,'') END) as ProjectName,
SUM(M.EstHours) as BudgetedTime,
SUM(ISNULL(TM.HoursDone, 0)) as Totalhours
 FROM Projects P
LEFT JOIN (SELECT ModuleID, ProjectID,ModuleName,EstHours FROM Modules) M
ON P.ProjectID = M.ProjectID
JOIN (select T.ProjectID,d.ForUserId,HoursDone from Timesheet t
join DevAppointment d
on t.DevApptID=d.DevApptID) TM on P.ProjectID = TM.ProjectID
WHERE TM.ForUserId = @UserID
group by P.ProjectID,ProjectName,ProjectNum) d 
order by ProjectName
GO