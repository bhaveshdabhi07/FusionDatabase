SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create Procedure [dbo].[SP_ONBOARD_SKILLS_BY_SKILLTYPEID]
(
	@StaffDetailID AS INT,
	@SkillTypeID AS INT
)
AS
BEGIN
	select us.ID,us.FromDate, us.ToDate,us.Description,us.RatingID,r.Value Rating,
	us.InstitutionID,i.Value Institution,us.QualFilename
	 from StaffSkill us
	join Lookup st on us.SkillTypeID = st.LookupID
	left join Lookup i on us.InstitutionID = i.LookupID
	left join Lookup r on us.RatingID = r.LookupID
	where us.StaffDetailID=@StaffDetailID and us.SkillTypeID=@SkillTypeID
END
GO