SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnFormatCellNumber](@Cell VARCHAR(100))
	RETURNS VARCHAR(100)
AS
BEGIN
	--SET @Cell = REPLACE(@cell, '27', '')
	SET @Cell = REPLACE(@Cell, ' ', '')
	SET @Cell = REPLACE(@cell, '-', '')
	SET @Cell = REPLACE(@cell, '(0)', '')
	SET @Cell = REPLACE(@cell, ')', '')
	SET @Cell = REPLACE(@cell, '(', '')
	SET @Cell = REPLACE(@cell, '+', '')
	SET @Cell = REPLACE(@cell, '/', '')

	IF SUBSTRING(@Cell, 1, 1) = '0'
	BEGIN
		SET @Cell = '27' + SUBSTRING(@Cell, 2, 8000)
	END

	RETURN @Cell
END
GO