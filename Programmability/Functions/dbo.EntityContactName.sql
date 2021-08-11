SET QUOTED_IDENTIFIER ON

SET ANSI_NULLS OFF
GO
CREATE Function [dbo].[EntityContactName](@sTitle as varchar(10), @sInitials as varchar(10), 
@sFirstName as varchar(50), @sSurname as varchar(50)) Returns Varchar(50)
AS
BEGIN
DECLARE @mskNAME as varchar(50),
	@sField as varchar(50),
	@iIn as Int,
	@iSpIn as int
Select @mskNAME = OptVal from Options Where OptName = 'MASK_NAME'

Set @iIn = (CharIndex('?', @mskNAME))
While (@iIn <> 0)
BEGIN
	Set @sField = substring(@mskNAME, @iIn, len(@mskNAME) - @iIn + 1)
	Set @iSpIn = (CharIndex(' ', @sField))
	if (@iSpIn = 0)
	BEGIN
		Set @sField = substring(@sField, 2, len(@sField) - 1)
	END
	ELSE
	BEGIN
		Set @sField = substring(@sField, 2, @iSpIn - 2)
	END
	SET @mskNAME = Replace(@mskNAME, '?' + @sField, Case lower(@sField)  When 'title' Then isnull(@sTitle,'')
							When 'firstname' Then isnull(@sFirstName,'')
							When 'surname' Then isnull(@sSurname,'')
							When 'initials' Then isnull(@sInitials ,'')
							Else 'Unknown' END)
	Set @iIn = (CharIndex('?', @mskNAME))
END
	Return @mskNAME
END
GO