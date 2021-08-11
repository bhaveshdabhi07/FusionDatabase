SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create Procedure [dbo].[SP_CheckUsername]
(
	@Username nvarchar(100)
)
AS
BEGIN
	Declare @UserCount int
	select @UsERcOUNT=COUNT(ID) from Register where Email=@Username
	select @UserCount
END
GO