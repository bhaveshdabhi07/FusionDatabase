SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_SKILL_DETAIL]
(
	@Start AS INT,
	@Length AS INT,
	@SortBy as int ,
	@SortOrder as Nvarchar(max),
	@IsAdmin as bit,
	@UserID as int,
	@StaffIDs as Nvarchar(max),
	@DivisionIDs as Nvarchar(max),
	@BusinessUnitIDs  as Nvarchar(max),
	@AreaName as Nvarchar(max),
	@ProvinceName as Nvarchar(max),
	@IsDetail as bit,
	@FilterStaffIDs as Nvarchar(max)
)
as
Begin
Declare @Count int=0

select @Count=COUNT(stf.StaffID) from Staff stf
 LEFT JOIN (SELECT S.STAFFID,(select top 1 City from StaffAddress a 
  where (a.AddressType = 'Physical Address') and a.StaffID = S.StaffID) AS City,
  (select top 1 Region from StaffAddress a 
  where (a.AddressType = 'Physical Address') and a.StaffID = S.StaffID) AS Region
FROM Staff AS S) SD 
on stf.StaffID = SD.StaffID
where stf.isActive=1 and
((@IsAdmin =1) or
(@IsAdmin=0 and 
stf.StaffID in (select StaffID from Users 
where UserID=@UserID or UserID in 
(select UserID from onlineSkillApproval 
where ForUserID=@UserID))))
and (isnull(@StaffIDs,'')='' OR CharIndex(',' + convert(varchar,stf.StaffID ) +',' ,  ',' + @StaffIDs + ',') > 0) 
and (isnull(@DivisionIDs,'')='' OR CharIndex(',' + convert(varchar,stf.Departmentid ) +',' ,  ',' + @DivisionIDs + ',') > 0)
and (isnull(@BusinessUnitIDs,'')='' OR CharIndex(',' + convert(varchar,stf.JobDepartment ) +',' ,  ',' + @BusinessUnitIDs + ',') > 0)
and (isnull(@AreaName,'')='' OR SD.City like '%'+@AreaName+'%') 
and (isnull(@ProvinceName,'')='' OR SD.Region like '%'+@ProvinceName+'%') 
and ((@IsDetail=0) or
(@IsDetail=1 and CharIndex(',' + convert(varchar, stf.StaffID) +',' ,  ',' + @FilterStaffIDs + ',') > 0))
declare @temp table(
Skilevel1 varchar(max),
Skilevel2 varchar(max),
Skilevel3 varchar(max),
Rating int,
RatingCmp varchar(max),
Year int,
YearCmp varchar(max)
);
 select 
 @Count AS 'RowCount',
 stf.StaffID,
 stf.JobDepartment,
 stf.Departmentid,
 stf.DateModified,
 (isnull(stf.Firstname,'')+' '+ISNULL(stf.Surname,'')) as StaffName,
 dep.Value as DeparmentName, 
 jobdep.Value as JobDepartmentName,
 SD.City as AreaName,
 SD.Region as ProvinceName,
 stf.StaffNum,
 '' as MatchSkillsList,
 stf.StaffPicture,
 stf.Firstname as FirstName,
 stf.Surname as Surname,
 STUFF((select distinct ','+sl1.Value from UserSkill usl
left join Lookup sl1
on usl.SkillTypeID=sl1.LookupID
left join Lookup sl2
on sl1.TempID=sl2.LookupID
where
usl.StaffID=stf.StaffID and sl2.Class='KeySkillType'FOR XML PATH('')),1,1,'') AS KeySkills,
STUFF((select distinct ','+sl1.Value from UserSkill usl
left join Lookup sl1
on usl.SkillTypeID=sl1.LookupID
left join Lookup sl2
on sl1.TempID=sl2.LookupID
where
usl.StaffID=stf.StaffID and sl2.Class='VerticalBusiness'FOR XML PATH('')),1,1,'') AS BusinessSkills,
STUFF((select distinct ','+sl1.Value from UserSkill usl
left join Lookup sl1
on usl.SkillTypeID=sl1.LookupID
left join Lookup sl2
on sl1.TempID=sl2.LookupID
where
usl.StaffID=stf.StaffID and sl2.Class='CertificationType'FOR XML PATH('')),1,1,'') AS QualificationsSkills
 from Staff stf
 left join Lookup dep
   on stf.Departmentid = dep.LookupID
  left join  Lookup jobdep
  on stf.JobDepartment = jobdep.LookupID
  LEFT JOIN (SELECT S.STAFFID,(select top 1 City from StaffAddress a 
  where (a.AddressType = 'Physical Address') and a.StaffID = S.StaffID) AS City,
  (select top 1 Region from StaffAddress a 
  where (a.AddressType = 'Physical Address') and a.StaffID = S.StaffID) AS Region
FROM Staff AS S) SD 
on stf.StaffID = SD.StaffID
where stf.isActive=1 and
((@IsAdmin =1) or
(@IsAdmin=0 and 
stf.StaffID in (select StaffID from Users 
where UserID=@UserID or UserID in 
(select UserID from onlineSkillApproval 
where ForUserID=@UserID))))
and (isnull(@StaffIDs,'')='' OR CharIndex(',' + convert(varchar,stf.StaffID ) +',' ,  ',' + @StaffIDs + ',') > 0) 
and (isnull(@DivisionIDs,'')='' OR CharIndex(',' + convert(varchar,stf.Departmentid ) +',' ,  ',' + @DivisionIDs + ',') > 0)
and (isnull(@BusinessUnitIDs,'')='' OR CharIndex(',' + convert(varchar,stf.JobDepartment ) +',' ,  ',' + @BusinessUnitIDs + ',') > 0)
and (isnull(@AreaName,'')='' OR SD.City like '%'+@AreaName+'%') 
and (isnull(@ProvinceName,'')='' OR SD.Region like '%'+@ProvinceName+'%') 
and ((@IsDetail=0) or
(@IsDetail=1 and CharIndex(',' + convert(varchar, stf.StaffID) +',' ,  ',' + @FilterStaffIDs + ',') > 0))
order by
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN dep.Value END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN dep.Value END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN jobdep.Value END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN jobdep.Value END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
            THEN (isnull(stf.Firstname,'')+' '+ISNULL(stf.Surname,'')) END ASC,
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN (isnull(stf.Firstname,'')+' '+ISNULL(stf.Surname,'')) END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
            THEN stf.StaffNum END ASC,
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
            THEN stf.StaffNum END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
            THEN SD.City END ASC,
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
            THEN SD.City END DESC,
CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'
            THEN SD.Region END ASC,
      CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'
            THEN SD.Region END DESC,
CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'
            THEN stf.DateModified END ASC,
      CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'
            THEN stf.DateModified END DESC,
CASE WHEN @SortBy = 0  
            THEN stf.DateModified END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
End
GO