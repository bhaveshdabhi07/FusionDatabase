SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[NoOfDaysWorked](@CycStart DATETIME, @CycEnd DATETIME, @StaffID INT)
	RETURNS INT
AS 
BEGIN
	DECLARE @TempDate DATETIME
	DECLARE @WorkDay VARCHAR(200)
	DECLARE @Index INT
	DECLARE @Days TABLE (WEEK_DAY INT)

	SET @WorkDay = (SELECT LPD.WorkDays FROM Staff S LEFT JOIN LeaveProfileDetails LPD ON LPD.LeavedefaultID = S.LeaveProfileID WHERE S.StaffID = @StaffID)
	SET @Index = CHARINDEX(',', @WorkDay, 1)

	WHILE @Index > 0 
	BEGIN
		INSERT INTO @Days 
		SELECT CONVERT(INT,SUBSTRING(@WorkDay,1, @Index - 1))
		SET @WorkDay = SUBSTRING(@WorkDay, @Index + 1, LEN(@WorkDay))
		SET @Index = CHARINDEX(',', @WorkDay, 1)
	END 

	INSERT INTO @Days 
	SELECT CONVERT(INT, @WorkDay )

	SET @TempDate = @CycStart

	DECLARE @WorkDays TABLE(
	  DayInCycle DATETIME ,
	  isWorkDay INT,
	  isHoliday INT
	)

	DELETE FROM @WorkDays
	
	WHILE  @TempDate < @CycEnd
	BEGIN
		INSERT INTO @WorkDays
		SELECT @TempDate, CASE WHEN CONVERT(VARCHAR, DATEPART(dw,@TempDate)) IN (SELECT WEEK_DAY FROM @Days ) THEN 1 ELSE 0 END as [WorkDay],0 as [Holiday]
		SET @TempDate = DATEADD(d, 1, @TempDate)
	END

	UPDATE @WorkDays
		SET isWorkDay = 0, isHoliday = 1 
	FROM (
		SELECT 
			PH.[Date]
		FROM PublicHoliday PH
		LEFT JOIN Lookup L ON L.LookupID = PH.CountryID
		LEFT JOIN Staff S ON S.CountryID = L.Value	
		WHERE PH.[Date] BETWEEN @CycStart AND @CycEnd
		AND S.StaffID = @StaffID
	) Z 
	WHERE DayInCycle = Z.[Date]

	RETURN (SELECT SUM(isWorkDay) as [WorkDays] FROM @WorkDays)
END
GO