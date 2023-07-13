SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_AcceptStaffTerms]
(@StaffDetailID int,
@OnboardingID int,
@Feedback nvarchar(max))
as
begin
	Update StaffDetails set TermsCondition=1,
	OnboardStaffStatusID=(select top 1 LookupID from Lookup where Class='OnboardStaffStatus' and Value='Capture Complete' ) 
	where StaffDetailsID=@StaffDetailID

	IF(@OnboardingID IS NOT NULL)
	BEGIN
	Update Onboarding set TermsCondition=1,Feedback = @Feedback
	where OnboardingID=@OnboardingID
	END
end
GO