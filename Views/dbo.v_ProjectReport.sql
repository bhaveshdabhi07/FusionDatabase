SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO







CREATE VIEW [dbo].[v_ProjectReport]
AS
SELECT 
P.ProjectName as [Project Name],
Sum(isnull(M.EstHours,0)) as [Estimated Hours],
Round(Sum(isnull(HoursCaptured,0)),2) as [Captured Hours]
FROM Projects P
--Client
LEFT JOIN (SELECT entityID, Company FROM Entity) E
	ON P.EntityID =E.EntityID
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
LEFT JOIN 	(SELECT ProjectID, AVG(isnull(isnull(DA.StaffCurrentRate,S.StaffRatePerc),100.00)) as [AvgOutput], sum((isnull(isnull(DA.StaffCurrentRate,S.StaffRatePerc),100.00) /100) * (cast(datediff(n, [Date], EndDate) as float) /60)) as [AdjustedHours]  FROM DevAppointment DA
		LEFT JOIN (SELECT UserID, StaffID FROM Users) U 
			ON DA.ForUserID = U.UserID
		LEFT JOIN (SELECT StaffID, StaffRatePerc FROM Staff) S
			ON U.StaffID = S.StaffID
		Group By ProjectID
		) AO
ON P.ProjectID = AO.ProjectID
GROUP BY P.ProjectName

GO