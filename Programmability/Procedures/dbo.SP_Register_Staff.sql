SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_Register_Staff]
(
	@RegisterType RegisterType readonly,
	@UserID int
)
as
--Created by :       
--Created date :   
--Modified by : Bhavesh Dabhi  
--Last modified : 2024/05/27      
--Comments    : Added Uselevel linked with division  
BEGIN
	Declare @userlevelID int
	Declare @DepartmentID int = (select top 1 DepartmentID from @RegisterType)
	Declare @DivisionID int = (select top 1 DivisionID from OnboardJobDeparment where OnboardJobDepID = @DepartmentID)
	set @userlevelID = (select top 1 TempID from Lookup where LookupID = @DivisionID)
	IF(@userlevelID IS NULL)
	BEGIN
		set @userlevelID = (select top 1 UserLevelID from UserLevel where UserLevel='Staff Onboarding')
	END

	insert into Register(Firstname,Surname,Email,MobileNo,Password,CreatedDate,UserLevelID,DepartmentID,RegionID,HowDidYouHereAboutUs,CreatedBy)
	select  Firstname,Surname,Email,MobileNo,Password,CreatedDate,@userlevelID,DepartmentID,RegionID,HowDidYouHereAboutUs,@UserID from @RegisterType
END
GO