SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_Register_Staff]
(
	@RegisterType RegisterType readonly
)
as
BEGIN
	Declare @userlevelID int=(select top 1 UserLevelID from UserLevel where UserLevel='Staff Onboarding')
	insert into Register(Firstname,Surname,Email,MobileNo,Password,CreatedDate,UserLevelID,DepartmentID,RegionID)
	select  Firstname,Surname,Email,MobileNo,Password,CreatedDate,@userlevelID,DepartmentID,RegionID from @RegisterType
END
GO