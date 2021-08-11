SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Function [dbo].[fnValidEmail](@sEmailAdr varchar(300)) returns bit
BEGIN

	DECLARE @Addr varchar(300)
	DECLARE @iChrInd int
	DECLARE @iAtCount int
	DECLARE @iLastAtIndex int
	DECLARE @cCurrent char(1)
	Set @Addr = lower(ltrim(rtrim(isnull(@sEmailAdr,''))))
	Set @iChrInd  = 0
	Set @iAtCount = 0

	while @iChrInd < len(@Addr)
	BEGIN
		SET  @iChrInd = @iChrInd + 1
		SET @cCurrent = SubString(@addr,@iChrInd,1)
		if ((@cCurrent >= 'a') AND (@cCurrent <= 'z')) OR ((@cCurrent >= '0') AND (@cCurrent <= '9')) 
			OR (@cCurrent='@') OR (@cCurrent='.') OR (@cCurrent='-') OR (@cCurrent='_')
		BEGIN
		 	if (@cCurrent = '@') 
			BEGIN
				Set @iAtCount = @iAtCount + 1
				Set @iLastAtIndex = @iChrInd
			END
		END
		ELSE
		BEGIN
			--Invalid Char Found
			return 0
		END
	END
	--Only allow 1 @
	if (@iAtCount <> 1) return 0
	--Check for @ at beginning
	if (left(@Addr,1) = '@') return 0
	--Check for @ at the end
	if (right(@Addr,1) = '@') return 0
	--Check for _-. at beginning
	if (left(@Addr,1)='.') OR (left(@Addr,1)='-') OR (left(@Addr,1)='_') return 0
	--Check for . at the end
	if (right(@Addr,1) = '.') return 0
	
	--Check for . after @
	if (substring(@Addr,@iLastAtIndex+1,1) = '.') return 0

	Return 1
END
GO