SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_WidgetTopFiveProjects]
@userID nvarchar(max),
@BusinessUnit nvarchar(max),
@DivisionID nvarchar(max),
@StartDate DATETIME,
@EndDate DATETIME
As


DECLARE @SumHours decimal

Select  @SumHours = SUM(HoursDone) FROM TimeSheet
Where TimesheetDate BETWEEN @StartDate AND @EndDate
AND (CharIndex(',' + convert(varchar, DeveloperID) +',' ,  ',' + @userID + ',') > 0)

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
AND (CharIndex(',' + convert(varchar, TS.DeveloperID) +',' ,  ',' + @userID + ',') > 0)
GROUP BY P.ProjectName
ORDER BY SUM(HoursDone) desc

GO