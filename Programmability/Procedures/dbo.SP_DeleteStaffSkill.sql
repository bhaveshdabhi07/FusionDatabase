SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Procedure [dbo].[SP_DeleteStaffSkill]
(
	@SkillID int
 )
 as
 Begin
	delete from StaffSkill where ID=@SkillID
 End
GO