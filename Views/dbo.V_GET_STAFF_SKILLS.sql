SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_GET_STAFF_SKILLS]
AS
select 
us.ID,
us.StaffDetailID,
st.TempID,
us.SkillTypeID,
us.Description,
us.InstitutionID,
us.YearID,
us.ExperienceID,
us.RatingID,
st.Value as SkillType,
us.QualFilename,
us.CreatedDate,
i.Value as Institution,
y.Value as [Year],
e.Value as Experience,
r.Value as Rating,
s.Firstname+' '+s.Surname as StaffName
 from StaffSkill us
join StaffDetails s on us.StaffDetailID = s.StaffDetailsID
join Lookup st on us.SkillTypeID = st.LookupID
left join Lookup i on us.InstitutionID = i.LookupID
left join Lookup y on us.YearID = y.LookupID
left join Lookup e on us.ExperienceID = e.LookupID
left join Lookup r on us.RatingID = r.LookupID
GO