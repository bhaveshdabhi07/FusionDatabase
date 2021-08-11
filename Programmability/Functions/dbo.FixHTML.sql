SET QUOTED_IDENTIFIER ON

SET ANSI_NULLS OFF
GO
CREATE Function [dbo].[FixHTML](@sString nVarchar(4000), @bMakeNBSPifEmpty bit) Returns nVarchar(4000)
as
BEGIN
	DECLARE @sRet nVarChar(4000)
	SET @sRet = Replace(isnull(@sString,''),'&','&amp;')
	SET @sRet = Replace(@sRet,'<','&lt;')
	SET @sRet = Replace(@sRet,'>','&gt;')
	SET @sRet = Replace(@sRet,'"','&quot;')
	SET @sRet = Replace(@sRet,char(13) + char(10),' ')
	
	If (isnull(@bMakeNBSPifEmpty,0) = 1)
	BEGIN
		if (rtrim(ltrim(@sRet)) = '') SET @sRet = '&nbsp;'
	END
	Return @sRet
END
GO