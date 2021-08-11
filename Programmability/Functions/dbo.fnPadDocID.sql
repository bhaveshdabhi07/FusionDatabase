SET QUOTED_IDENTIFIER, ANSI_NULLS OFF
GO
CREATE Function [dbo].[fnPadDocID] (@sToPad varchar(20), @iSize int)
Returns varchar(30)
AS
BEGIN
	DECLARE @iPad INT, @sRet varchar(30)
	Set @sRet = @sToPad
	Set @iPad = @iSize - Len(@sRet)
	IF (@iSize >= 30) Set @iSize=30
	IF (@iPad > 0)
	BEGIN
		WHILE (Len(@sRet) < @iSize) SET @sRet = '0' + @sRet
	END
	Return @sRet
END
GO