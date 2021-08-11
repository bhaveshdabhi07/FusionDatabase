SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE Procedure [dbo].[SP_STAFF_SKILLS_BY_SKILLTYPEID]
(
	@StaffID AS INT,
	@SkillTypeID AS INT
)
AS
BEGIN
	select us.ID,us.FromDate, us.ToDate,us.Description,us.RatingID,r.Value Rating,
	us.InstitutionID,i.Value Institution,us.QualFilename,us.CreatedDate,us.DateModified
	 from UserSkill us
	join Staff s on us.StaffID = s.StaffID
	join Lookup st on us.SkillTypeID = st.LookupID
	left join Lookup i on us.InstitutionID = i.LookupID
	left join Lookup r on us.RatingID = r.LookupID
	where s.isActive = 1 and us.StaffID=@StaffID and us.SkillTypeID=@SkillTypeID
END
GO