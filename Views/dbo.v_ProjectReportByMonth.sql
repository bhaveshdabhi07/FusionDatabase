SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO







CREATE VIEW [dbo].[v_ProjectReportByMonth]
AS
SELECT TOP 100 PERCENT
P.ProjectName as [Project Name],
Round(Sum(isnull(HoursCaptured,0)),2) as [Captured Hours],
DATENAME(month, DA.EndDate) as [Month],DATEPART(month, DA.EndDate) as [MonthPart], DATEPART(year, DA.EndDate) as [Year]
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
LEFT JOIN (SELECT ProjectID, sum(cast(datediff(n, [Date], EndDate) as float) /60) as [HoursCaptured], sum(ceiling(cast(datediff(n, [Date], EndDate) as float) /60)) as [RoundedHours],EndDate FROM DevAppointment group by ProjectID,endDate) DA
	ON P.ProjectID  = DA.ProjectID
WHERE isnull(DA.EndDate,'') <> ''
GROUP BY DATENAME(month, DA.EndDate),Datepart(MONTH,DA.EndDate),Datepart(YEAR,DA.EndDate),P.ProjectName
ORDER BY P.ProjectName,Datepart(YEAR,DA.EndDate),Datepart(MONTH,DA.EndDate)

GO