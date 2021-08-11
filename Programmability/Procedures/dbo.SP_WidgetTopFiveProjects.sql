SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
--USE [Fusion_Kegtails]
--GO
--/****** Object:  StoredProcedure [dbo].[SP_WidgetTopFiveProjects]    Script Date: 2021/03/09 08:15:16 ******/
--SET ANSI_NULLS ON
--GO
--SET QUOTED_IDENTIFIER ON
--GO

CREATE procedure [dbo].[SP_WidgetTopFiveProjects]
@userID INT,
@StartDate DATETIME,
@EndDate DATETIME,
@BusinessUnit nvarchar(max),
@DivisionID nvarchar(max)

As


DECLARE @SumHours decimal

Select  @SumHours = SUM(HoursDone) FROM TimeSheet
Where TimesheetDate BETWEEN @StartDate AND @EndDate
AND DeveloperID = @userID

SELECT TOP 5
P.ProjectName,
SUM(TS.HoursDone) As Value,
SUM(TS.HoursDone)/@SumHours * 100 As Per
FROM Timesheet TS
LEFT JOIN Projects P
ON P.ProjectID = TS.ProjectID
LEFT JOIN ProjectManagers pm
ON TS.ProjectID = pm.ProjectId
WHERE CAST(TS.TimesheetDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND TS.DeveloperID = @userID
GROUP BY P.ProjectName
ORDER BY SUM(HoursDone) desc
GO