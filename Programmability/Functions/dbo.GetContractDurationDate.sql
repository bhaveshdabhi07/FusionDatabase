SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[GetContractDurationDate](@ProjectID as INT, @StartDate as DATETIME, @StockID as INT, @Duration as FLOAT)
	RETURNS DATETIME
AS
BEGIN
	DECLARE @EndDate DATETIME
	DECLARE @RentalPeriodType INT
	DECLARE @tempDate DATETIME
	--DECLARE @Duration FLOAT
	DECLARE @Days TABLE
	(
		DurationDate DATETIME,
		IsHoliDay INT,
		IsWorkDay INT,
		ISCharged FLOAT
	)

	--SET @ProjectID = 10476
	--SET @StockID = 1010347
	--SET @StartDate = '2014-03-20 10:00:00'
	SET @TempDate = @StartDate
	SET @RentalPeriodType = (SELECT RentalPeriodType FROM AccStock WHERE StockID = @StockID)
	--SET @Duration = (SELECT RentalDuration FROM AccStock WHERE StockID = @StockID)

	IF @RentalPeriodType = 1
	BEGIN
		SET @EndDate = DATEADD(HOUR, @Duration, @StartDate)
		WHILE @TempDate < @EndDate
		BEGIN
			INSERT INTO @Days (DurationDate, IsHoliDay, IsWorkDay, IsCharged)
			SELECT @tempDate, 0,CASE WHEN DATEPART(dw, @tempDate) IN (2,3,4,5,6) THEN 1 ELSE 0 END,0
			SET @TempDate = DATEADD(HOUR, 1, @TempDate)
		END
	END
	IF @RentalPeriodType = 2 OR @RentalPeriodType = 3
	BEGIN
		SET @EndDate = DATEADD(DAY, @Duration, @StartDate)
		WHILE @TempDate < @EndDate
		BEGIN
			INSERT INTO @Days (DurationDate, IsHoliDay, IsWorkDay, IsCharged)
			SELECT @tempDate, 0,CASE WHEN DATEPART(dw, @tempDate) IN (2,3,4,5,6) THEN 1 ELSE 0 END,0
			SET @TempDate = DATEADD(DAY, 1, @TempDate)
		END
	END
	IF @RentalPeriodType = 4
	BEGIN
		SET @EndDate = DATEADD(DAY, @Duration * 7, @StartDate)
		WHILE @TempDate < @EndDate
		BEGIN
			INSERT INTO @Days (DurationDate, IsHoliDay, IsWorkDay, IsCharged)
			SELECT @tempDate, 0,CASE WHEN DATEPART(dw, @tempDate) IN (2,3,4,5,6) THEN 1 ELSE 0 END,0
			SET @TempDate = DATEADD(DAY, 7, @TempDate)
		END
	END
	IF @RentalPeriodType = 5
	BEGIN
		SET @EndDate = DATEADD(MONTH, @Duration, @StartDate)
		WHILE @TempDate < @EndDate
		BEGIN
			INSERT INTO @Days (DurationDate, IsHoliDay, IsWorkDay, IsCharged)
			SELECT @tempDate, 0,CASE WHEN DATEPART(dw, @tempDate) IN (2,3,4,5,6) THEN 1 ELSE 0 END,0
			SET @TempDate = DATEADD(MONTH, 1, @TempDate)
		END
	END

	UPDATE @Days
		Set IsHoliDay = 1,
			IsWorkDay = 0
	WHERE DurationDate in (
	SELECT 
		D.DurationDate
	FROM @Days D
	INNER JOIN PublicHoliday ph ON CONVERT(VARCHAR, ph.[Date], 111) = CONVERT(VARCHAR, CONVERT(DATETIME, D.DurationDate), 111)
	) 

	UPDATE @Days 
		SET IsCharged = 1
	WHERE IsWorkday = 1

	IF (SELECT ISNULL(IsPublic,0) FROM projects WHERE ProjectID = @ProjectID) = 1 
	BEGIN
		UPDATE @Days 
			SET IsCharged = 1 
		WHERE IsHoliday = 1
	END
	IF (SELECT ISNULL(isSaturday,0) FROM projects WHERE ProjectID = @ProjectID) = 1 
	BEGIN
		UPDATE @Days 
			SET IsCharged = 1 
		WHERE DATEPART(dw, DurationDate) = 7
	END
	IF (SELECT ISNULL(isSunday,0) FROM projects WHERE ProjectID = @ProjectID) = 1 
	BEGIN
		UPDATE @Days 
			SET IsCharged = 1 
		WHERE DATEPART(dw, DurationDate) = 1
	END

	SET @Duration = (SELECT SUM(IsCharged) FROM @Days)
	SET @EndDate = @StartDate
	
	IF (SELECT ISNULL(isHalfDay,0) FROM projects WHERE ProjectID = @ProjectID) = 1 
	BEGIN
		IF @RentalPeriodType = 1
		BEGIN
			SET @Duration = @Duration + 12
			SET @EndDate = DATEADD(HOUR, @Duration, @StartDate)
		END 
		IF @RentalPeriodType = 2 OR @RentalPeriodType = 3
		BEGIN
			SET @Duration = @Duration + 0.5
			SET @EndDate = DATEADD(DAY, @Duration, @StartDate)
		END 
		IF @RentalPeriodType = 4 
		BEGIN
			SET @Duration = @Duration + (0.5 / 7)
			SET @EndDate = DATEADD(DAY, (@Duration * 7), @StartDate)
		END 
		IF @RentalPeriodType = 5 
		BEGIN
			SET @Duration = @Duration + (0.5 /30)
			SET @EndDate = DATEADD(MONTH, @Duration, @StartDate)
		END 
	END

	RETURN @EndDate
END
GO