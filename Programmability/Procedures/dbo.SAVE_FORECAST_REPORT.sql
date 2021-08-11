SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SAVE_FORECAST_REPORT](
   @Projects ForeCastProject READONLY,
   @Modules ForeCastModule READONLY,
   @ModuleWeekHours ForeCastWeekModule READONLY,
   @StartDate Datetime,
   @EndDate DateTime)
AS
BEGIN
DECLARE @ProjectCount INT=(select COUNT(1) from @Projects); 
DECLARE @ModuleCount INT=(select COUNT(1) from @Modules); ; 

if(@ProjectCount>0)
BEGIN
	--update project details
	UPDATE T
SET IsInActive = TT.IsInActive,DateStart=TT.DateStart,DateEnd=TT.DateEnd,HoursSpent=TT.HoursSpent
FROM Projects T
JOIN @Projects TT
	ON T.ProjectID = TT.ProjectID
END
	
	if(@ModuleCount>0)
BEGIN
	--update modules details
	UPDATE T
SET DueDate = TT.DueDate,Status=TT.Status,StartDate=TT.StartDate,EndDate=TT.EndDate,EstHours=TT.EstHours
FROM Modules T
JOIN @Modules TT
	ON T.ModuleID = TT.ModuleID

/* Remove Non existing Week Dates from database*/
DELETE T
	FROM ModuleWeekHours T
WHERE T.StartDate >= @StartDate
	AND T.StartDate < @EndDate
	AND T.ModuleID in (select ModuleID from @ModuleWeekHours)
	AND NOT EXISTS (SELECT
			1
		FROM @ModuleWeekHours TT
		WHERE TT.ModuleID = T.ModuleID
			AND TT.StartDate = T.StartDate
			AND TT.EndDate = T.EndDate)

/* Updating existing Week Dates */
UPDATE T
SET Hours = TT.WeekHours
FROM ModuleWeekHours T
JOIN @ModuleWeekHours TT
	ON T.ModuleID = TT.ModuleID
			AND T.StartDate = TT.StartDate
			AND T.EndDate = TT.EndDate
WHERE T.StartDate >= @StartDate
			AND T.StartDate < @EndDate
			AND T.ModuleID in (select ModuleID from @ModuleWeekHours)

	--Insert Week Dates
	INSERT INTO ModuleWeekHours (ModuleID,StartDate,EndDate,Hours)
		SELECT
			TT.ModuleID
			,TT.StartDate
			,TT.EndDate
			,TT.WeekHours
		FROM @ModuleWeekHours TT
		WHERE NOT EXISTS (SELECT
				1
			FROM ModuleWeekHours T
			WHERE T.ModuleID = TT.ModuleID
			AND T.StartDate = TT.StartDate
			AND T.EndDate = TT.EndDate
			AND T.StartDate >= @StartDate
			AND T.StartDate < @EndDate)
END
END
GO