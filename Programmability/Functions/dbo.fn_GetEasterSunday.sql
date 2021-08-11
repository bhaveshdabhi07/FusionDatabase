SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE FUNCTION [dbo].[fn_GetEasterSunday](@Year INT) 
	RETURNS DateTime
	as
BEGIN
	DECLARE @G INT
	DECLARE @C INT
	DECLARE @H INT
	DECLARE @I INT

	DECLARE @Day INT
	DECLARE @Month INT

	SET @G = @Year % 19
	SET @C = @Year / 100
	SET @H = (@C - (@C /4) - ((8 * @C + 13) /25) + 19 * @G + 15) % 30
	SET @I = @H - (@H / 28) * ( 1 - (@H / 28) * (29 / (@H + 1)) * ((21 - @G) / 11))

	SET @Day = @I - ((@Year + (@Year / 4) + @I + 2 - @C + (@C / 4)) % 7) + 28
	SET @Month = 3

	IF @Day > 31
	BEGIN 
		SET @Month = @Month + 1
		SET @Day = @Day - 31
	END

	RETURN CONVERT(DATETIME, CONVERT(VARCHAR, @Year) + '/' + CONVERT(VARCHAR, @Month) + '/' + CONVERT(VARCHAR, @Day))

END
GO