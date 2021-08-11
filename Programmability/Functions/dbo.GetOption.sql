SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Function [dbo].[GetOption](@sCODE varchar(30)) Returns varchar(500)
as
BEGIN
	DECLARE @sRET varchar(500)
	Select @sRET = OptVal From Options Where OptName = @sCODE
	RETURN @sRET
END
GO