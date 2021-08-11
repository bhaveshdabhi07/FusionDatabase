SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SAVE_SKILL_TIMEALLOCATION](
   @TimeAllocation ForeCastTimeAllocation READONLY,
   @ModuleID int,
   @StartDate Datetime,
   @EndDate DateTime)
AS
BEGIN
/* Remove Non existing Time Allocation*/
DELETE T
	FROM  SkillTimeAllocation T
WHERE T.StartDate >= @StartDate
	AND T.StartDate < @EndDate
	AND T.ModuleID= @ModuleID
	AND NOT EXISTS (SELECT
			1
		FROM @TimeAllocation TT
		WHERE TT.ModuleID = T.ModuleID
			AND TT.StartDate = T.StartDate
			AND TT.EndDate = T.EndDate
			AND TT.SkillID= T.SkillID)

/* Updating existing Time Allocation */
UPDATE T
SET Hours = TT.Hours
FROM SkillTimeAllocation T
JOIN @TimeAllocation TT
	ON T.ModuleID = TT.ModuleID
			AND T.StartDate = TT.StartDate
			AND T.EndDate = TT.EndDate
			AND T.SkillID= TT.SkillID
WHERE T.StartDate >= @StartDate
			AND T.StartDate < @EndDate
			AND T.ModuleID =@ModuleID
			AND T.SkillID= TT.SkillID

	--Insert Time Allocation
	INSERT INTO SkillTimeAllocation (SkillID,ModuleID,StartDate,EndDate,Hours)
		SELECT
			TT.SkillID,
			TT.ModuleID
			,TT.StartDate
			,TT.EndDate
			,TT.Hours
		FROM @TimeAllocation TT
		WHERE NOT EXISTS (SELECT
				1
			FROM SkillTimeAllocation T
			WHERE T.ModuleID = TT.ModuleID
			AND T.StartDate = TT.StartDate
			AND T.EndDate = TT.EndDate
			AND t.SkillID = TT.SkillID
			AND T.StartDate >= @StartDate
			AND T.StartDate < @EndDate)
END
GO