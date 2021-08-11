SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Function [dbo].[fn_NullFloatCheck](@Input VARCHAR(200))
	RETURNS FLOAT
BEGIN

	DECLARE @Return FLOAT
	
	SET @Input = LTRIM(RTRIM(@Input))
	
	IF @Input = ''
	BEGIN
		SET @Input = '0'
	END
	
	IF ISNUMERIC(@Input) = 0
	BEGIN
		SET @Return = 0
	END
	ELSE
	BEGIN
		SET @Return = CONVERT(FLOAT, @Input)
	END

	RETURN @Return 
END
GO