SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[CompareDate] (@Value1 varchar(200), @Value2 varchar(200), @expr varchar(5))
RETURNS bit
AS
BEGIN
declare @result bit

IF(ISDATE(@Value1) = 1 and ISDATE(@Value2) = 1)
BEGIN
	IF(@expr = '>=')
	BEGIN
		IF(CONVERT(DATE, Substring(@Value1, 1,CASE (Charindex(' ', @Value1)) WHEN 0 then LEN(@Value1) ELSE Charindex(' ', @Value1)-1 END)) >= CONVERT(DATE, @Value2))
		BEGIN
			set @result = 1
		END
		ELSE
		BEGIN
			set @result = 0
		END
	END
	ELSE IF(@expr = '<=')
	BEGIN 
		IF(CONVERT(DATE, Substring(@Value1, 1,CASE (Charindex(' ', @Value1)) WHEN 0 then LEN(@Value1) ELSE Charindex(' ', @Value1)-1 END)) <= CONVERT(DATE, @Value2))
		BEGIN
			set @result = 1
		END
		ELSE
		BEGIN
			set @result = 0
		END
	END
	
END
ELSE
BEGIN
	set @result = 0
END

Return @result
END
GO