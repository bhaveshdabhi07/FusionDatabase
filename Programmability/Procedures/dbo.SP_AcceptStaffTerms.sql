SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_AcceptStaffTerms]
(@StaffDetailID int)
as
begin
	Update StaffDetails set TermsCondition=1,
	OnboardStaffStatusID=(select top 1 LookupID from Lookup where Class='OnboardStaffStatus' and Value='Capture Complete' ) 
	where StaffDetailsID=@StaffDetailID
end
GO