SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create Procedure [dbo].[SP_OnboardLogin]
(
	@Username nvarchar(100), 
	@Password nvarchar(max)
)
AS
BEGIN
	select Top 1 * from Register where Email=@Username and Password=@Password
END
GO