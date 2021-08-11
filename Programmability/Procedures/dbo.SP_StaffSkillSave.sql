SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_StaffSkillSave]
(
  @StaffDetailId int,
  @StaffSkill StaffSkillType readonly
  )
as
Begin
Declare @ID INT
Select @ID=ID from @StaffSkill 
	IF(@ID=0)
	BEGIN
		insert into StaffSkill(StaffDetailID,SkillTypeID,Description,InstitutionID,YearID,ExperienceID,RatingID,QualFilename,CreatedDate)
		select  @StaffDetailId,SkillTypeID,Description,InstitutionID,YearID,ExperienceID,RatingID,QualFilename,GETDATE() from @StaffSkill
	END
	ELSE
	BEGIN
		 UPDATE StaffSkill 
		 SET
		 SkillTypeID=sk.SkillTypeID,Description=sk.Description,InstitutionID=sk.InstitutionID,
		 YearID=sk.YearID,ExperienceID=sk.ExperienceID,RatingID=sk.RatingID,QualFilename=sk.QualFilename
		 From StaffSkill s Inner Join @StaffSkill sk on s.ID = sk.ID
	END
end
GO