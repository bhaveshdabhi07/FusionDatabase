SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_DELETE_ONBOARDBYID]
(
@StaffDetailsID AS INT,
@OnboardingID AS INT
)
as
BEGIN
Delete from Onboarding where OnboardingID = @OnboardingID

DECLARE @Count int
set @Count = (select COUNT(*) from Onboarding where StaffDetailID = @StaffDetailsID)

IF(@Count = 0)
BEGIN
Delete from StaffOnboardAddress where StaffDetailID=@StaffDetailsID
Delete from StaffDoc where StaffDetailId=@StaffDetailsID AND OnboardingID = @OnboardingID
Delete from StaffReference where StaffDetailId=@StaffDetailsID
Delete from StaffHistory where StaffDetailId=@StaffDetailsID
Delete from StaffBankDetails where StaffDetailId=@StaffDetailsID
Delete from OtherDetails where StaffDetailId=@StaffDetailsID
Delete from DrivingLicense where StaffDetailsID=@StaffDetailsID
Delete from StaffSkill where StaffDetailID = @StaffDetailsID
Delete from StaffDetails where StaffDetailsID=@StaffDetailsID
END
END
GO