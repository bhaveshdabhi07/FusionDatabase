SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO





--PROJECT MANAGER
CREATE VIEW [dbo].[V_PROJECT_MANAGER]
AS
SELECT
P.ProjectID, P.CustomerSID, P.ProjectNotes, P.ControllerID, P.DivID,P.EntityContactID,
P.ProjectID as [ProjectNumber],P.ProjectStateID,PS.ProjectState,
E.Company,E.EntityID,E.accountnum,STF.Firstname,STF.Surname,STF.Firstname + ' ' + STF.Surname as [ProjectManager], STF.StaffID as [ProjectManagerID],  
P.ProjectName as [ProjectName],
convert(varchar,PDS.StartDate,111) as [StartDate],
convert(varchar,PDE.EndDate,111) as [EndDate],
convert(varchar,round(isnull(M.EstHours,0),2)) as [EstimatedHours],
convert(varchar,isnull(HoursCaptured,0)) as [CapturedHours],
convert(varchar,isnull(RoundedHours,0)) as [RoundedHours],
convert(varchar,cast(isnull(AO.AvgOutput,0) as int)) + '%' as [AvgTimeEfficiency],
convert(varchar,Round(isnull(AO.AdjustedHours,0),2))  as [AdjustedHours],
Convert(Varchar,
CASE WHEN isnull(M.EstHours,0) = 0 THEN 0.00
ELSE Round((isnull(HoursCaptured,0) / isnull(M.EstHours,0)) * 100,2) END) + '%'
as [ActualPerUsed],
Convert(Varchar,
CASE WHEN isnull(M.EstHours,0) = 0 THEN 0.00
ELSE Round((isnull(AO.AdjustedHours,0) / isnull(M.EstHours,0)) * 100,2) END) + '%'
as [AdjustedPerUsed]

FROM Projects P
--Client
LEFT JOIN (SELECT entityID, Company, accountnum FROM Entity) E ON P.EntityID =E.EntityID
--ProjectStatus
LEFT JOIN (SELECT ProjectStateID, ProjectState FROM ProjectState) PS ON PS.ProjectStateID =P.ProjectStateID
--ProjectManager
LEFT JOIN (SELECT StaffID, AccountNum, Firstname, Surname FROM Staff) STF ON STF.AccountNum = E.accountnum
--Start date
LEFT JOIN (SELECT ProjectID, min(ProjDate) as [StartDate] FROM ProjectDates where isnull(IsStartEndDate,0) = 1 Group by ProjectID) PDS
ON P.ProjectID = PDS.ProjectID
--End date
LEFT JOIN (SELECT ProjectID, max(ProjDate) as [EndDate] FROM ProjectDates where isnull(IsStartEndDate,0) = 1 Group by ProjectID) PDE
ON P.ProjectID = PDE.ProjectID
--Modules
LEFT JOIN (SELECT ProjectID, sum(isnull(EstHours,0)) as [EstHours] FROM Modules Group By ProjectID) M
ON P.ProjectID = M.ProjectID
--Timesheets
LEFT JOIN (SELECT ProjectID, sum(cast(datediff(n, [Date], EndDate) as float) /60) as [HoursCaptured], sum(ceiling(cast(datediff(n, [Date], EndDate) as float) /60)) as [RoundedHours] FROM DevAppointment group by ProjectID) DA
ON P.ProjectID  = DA.ProjectID
--Average of staff efficiency and reduced hours
LEFT JOIN (SELECT ProjectID, AVG(isnull(isnull(DA.StaffCurrentRate,S.StaffRatePerc),100.00)) as [AvgOutput], sum((isnull(isnull(DA.StaffCurrentRate,S.StaffRatePerc),100.00) /100) * (cast(datediff(n, [Date], EndDate) as float) /60)) as [AdjustedHours]  FROM DevAppointment DA
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON DA.ForUserID = U.UserID
LEFT JOIN (SELECT StaffID, StaffRatePerc FROM Staff) S
ON U.StaffID = S.StaffID
Group By ProjectID
) AO
ON P.ProjectID = AO.ProjectID





GO