SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Procedure [dbo].[SP_GET_STAFF_SKILLS]
(
	@Start AS INT,
	@Length AS INT,
	@SortBy AS INT,
	@SortOrder AS NVARCHAR(MAX),
	@StaffID AS INT,
	@SkillID AS INT
)
AS
BEGIN
	Declare @RowCount int
	select @RowCount=Count(SkillTypeID) from
	(select us.SkillTypeID from UserSkill us
	join Staff s on us.StaffID = s.StaffID
	join Lookup st on us.SkillTypeID = st.LookupID
	join Lookup sk on st.TempID=sk.LookupID
	where s.isActive = 1 and us.StaffID=@StaffID and (@SkillID is null or st.TempID=@SkillID)
	group by st.TempID, us.SkillTypeID,st.Value,sk.Class,sk.Value) grp

	select @RowCount [RowCount],sk.Class SkillClass,sk.Value SkillName, us.SkillTypeID,st.Value as SkillType,
	Sum(DATEDIFF(DAY, us.FromDate, us.ToDate)+1) Days,
	FORMAT(avg(Convert(decimal(3,2),isnull(r.Value,'0'))), '##.##') Rating,
	STUFF((select distinct ', ' + i1.Value from UserSkill usk1
		left join Lookup i1 on usk1.InstitutionID = i1.LookupID
	where usk1.SkillTypeID=us.SkillTypeID and usk1.StaffID=@StaffID
          FOR XML PATH('')), 1, 2, '') Institution,
		  cast(Year(Min(us.FromDate))as varchar(max)) [Year]
	 from UserSkill us
	join Staff s on us.StaffID = s.StaffID
	join Lookup st on us.SkillTypeID = st.LookupID
	join Lookup sk on st.TempID=sk.LookupID
	left join Lookup i on us.InstitutionID = i.LookupID
	left join Lookup r on us.RatingID = r.LookupID
	where s.isActive = 1 and us.StaffID=@StaffID and (@SkillID is null or st.TempID=@SkillID)
	group by st.TempID, us.SkillTypeID,st.Value,sk.Class,sk.Value
	order by
CASE WHEN @SortBy = 0 AND @SortOrder = 'ASC'
            THEN st.Value END ASC,
      CASE WHEN @SortBy = 0 AND @SortOrder = 'DESC'
            THEN st.Value END DESC,
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN Sum(DATEDIFF(DAY, us.FromDate, us.ToDate)+1) END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN Sum(DATEDIFF(DAY, us.FromDate, us.ToDate)+1) END DESC,
	 CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN avg(Convert(decimal(3,2),isnull(r.Value,'0'))) END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN avg(Convert(decimal(3,2),isnull(r.Value,'0'))) END DESC,
		CASE WHEN @SortBy = 0 
            THEN st.Value END ASC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
END


		  select * from UserSkill
GO