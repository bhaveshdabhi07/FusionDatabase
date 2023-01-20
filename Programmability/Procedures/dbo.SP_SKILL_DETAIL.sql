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
	@FilterStaffIDs as Nvarchar(max),
	@DynamicWhere VARCHAR(8000)
)
as
BEGIN
-------------------------------------------------
--DECLARE @Start AS INT = 0
--DECLARE @Length AS INT = 1000
--DECLARE @SortBy as int  = 1
--DECLARE @SortOrder as Nvarchar(max) ='ASC'
--DECLARE @IsAdmin as bit = 1
--DECLARE @UserID as int = 1
--DECLARE @StaffIDs as Nvarchar(max) = ''
--DECLARE @DivisionIDs as Nvarchar(max) =''
--DECLARE @BusinessUnitIDs  as Nvarchar(max) = ''
--DECLARE @AreaName as Nvarchar(max) = ''
--DECLARE @ProvinceName as Nvarchar(max) = ''
--DECLARE @IsDetail as bit = 0
--DECLARE @FilterStaffIDs as Nvarchar(max) = ''
--DECLARE @DynamicWhere VARCHAR(8000) = 'AND (KSTL2.Class = ''KeySkillType'' AND KSTL1.TempID = 23024 AND KSTL1.LookupID = 22606 AND USK.TotalDays < 365))'
---------------------------------------------------

IF OBJECT_ID(N'tempdb..#temp') IS NOT NULL
BEGIN
DROP TABLE #temp
END


CREATE TABLE #temp
(
	StaffID bigint,
	Class VARCHAR(500),
	Value VARCHAR(500),
	LookupID INT,
	TempID INT,
	Experience BIGINT
)


DECLARE @DynamicSQL VARCHAR(8000) = 
'
INSERT INTO #temp
SELECT 
	S.StaffID,
	KSTL2.Class As Class,
	KSTL1.Value  AS Value,
	KSTL1.LookupID LookupID,
	KSTL1.TempID AS TempID,
	USK.TotalDays AS TotalDays
FROM STAFF S
LEFT JOIN (select * from UserSkill where TotalDays is not null) USK
	ON USK.StaffID = S.StaffID 
LEFT JOIN Lookup KSTL1
	ON USK.SkillTypeID = KSTL1.LookupID
LEFT JOIN Lookup KSTL2
	ON KSTL1.TempID = KSTL2.LookupID 
WHERE KSTL1.Value IS NOT NULL
' +ISNULL(@DynamicWhere,'')

EXEC(@DynamicSQL)

Declare @Count int=0

SELECT @Count= COUNT(S.StaffID)
FROM (
	select 
		stf.StaffID,
		 stf.JobDepartment,
		 stf.Departmentid,
		 stf.DateModified,
		 (isnull(stf.Firstname,'')+' '+ISNULL(stf.Surname,'')) as StaffName,
		 SD.City as AreaName,
		 SD.Region as ProvinceName,
		 stf.StaffNum,
		 '' as MatchSkillsList,
		 stf.StaffPicture,
		 stf.Firstname as FirstName,
		 stf.Surname as Surname
	from Staff stf
	LEFT JOIN (SELECT S.STAFFID,(select top 1 City from StaffAddress a 
					  where (a.AddressType = 'Physical Address') and a.StaffID = S.StaffID) AS City,
					  (select top 1 Region from StaffAddress a 
					  where (a.AddressType = 'Physical Address') and a.StaffID = S.StaffID) AS Region
					FROM Staff AS S) SD 
		on stf.StaffID = SD.StaffID
	LEFT JOIN #temp T
		ON T.StaffID = STF.StaffID
	where stf.isActive=1 and
		((@IsAdmin =1) or (@IsAdmin=0 and stf.StaffID in (select StaffID from Users where UserID=@UserID or UserID in (select UserID from onlineSkillApproval where ForUserID=@UserID))))
		and (isnull(@StaffIDs,'')='' OR CharIndex(',' + convert(varchar,stf.StaffID ) +',' ,  ',' + @StaffIDs + ',') > 0) 
		and (isnull(@DivisionIDs,'')='' OR CharIndex(',' + convert(varchar,stf.Departmentid ) +',' ,  ',' + @DivisionIDs + ',') > 0)
		and (isnull(@BusinessUnitIDs,'')='' OR CharIndex(',' + convert(varchar,stf.JobDepartment ) +',' ,  ',' + @BusinessUnitIDs + ',') > 0)
		and (isnull(@AreaName,'')='' OR SD.City like '%'+@AreaName+'%') 
		and (isnull(@ProvinceName,'')='' OR SD.Region like '%'+@ProvinceName+'%') 
		and (isnull(@FilterStaffIDs,'')='' OR CharIndex(',' + convert(varchar, stf.StaffID) +',' ,  ',' + @FilterStaffIDs + ',') > 0)
		AND (ISNULL(@DynamicWhere,'') = '' OR T.StaffID IS NOT NULL)
	GROUP BY 
		stf.StaffID,
		stf.JobDepartment,
		stf.Departmentid,
		stf.DateModified,
		(isnull(stf.Firstname,'')+' '+ISNULL(stf.Surname,'')),
		SD.City,
		SD.Region,
		stf.StaffNum,
		stf.StaffPicture,
		stf.Firstname,
		stf.Surname
)S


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

	 STUFF((select distinct ',' + T.Value 
			from #temp T
			where T.StaffID=stf.StaffID and T.Class='KeySkillType'FOR XML PATH('')),1,1,'') AS KeySkills,

	 STUFF((select distinct ',' + T.Value 
			from #temp T
			where T.StaffID=stf.StaffID and T.Class='VerticalBusiness'FOR XML PATH('')),1,1,'') AS BusinessSkills,

	 STUFF((select distinct ','+T.Value 
			from #temp T
			where T.StaffID=stf.StaffID and T.Class='CertificationType'FOR XML PATH('')),1,1,'') AS QualificationsSkills,

	 STUFF((select distinct ','+T.Value 
			from #temp T
			where T.StaffID=stf.StaffID and T.Class='InternalTraining'FOR XML PATH('')),1,1,'') AS InternalTrainingSkills

from Staff stf
left join Lookup dep
	on stf.Departmentid = dep.LookupID
left join  Lookup jobdep
	on stf.JobDepartment = jobdep.LookupID
LEFT JOIN (SELECT S.STAFFID,(select top 1 City from StaffAddress a where (a.AddressType = 'Physical Address') and a.StaffID = S.StaffID) AS City,(select top 1 Region from StaffAddress a where (a.AddressType = 'Physical Address') and a.StaffID = S.StaffID) AS Region FROM Staff AS S) SD 
	on stf.StaffID = SD.StaffID
LEFT JOIN #temp T
	ON T.StaffID = STF.StaffID

where stf.isActive=1 
	and ((@IsAdmin =1) or (@IsAdmin=0 and stf.StaffID in (select StaffID from Users where UserID=@UserID or UserID in (select UserID from onlineSkillApproval where ForUserID=@UserID))))
	and (isnull(@StaffIDs,'')='' OR CharIndex(',' + convert(varchar,stf.StaffID ) +',' ,  ',' + @StaffIDs + ',') > 0) 
	and (isnull(@DivisionIDs,'')='' OR CharIndex(',' + convert(varchar,stf.Departmentid ) +',' ,  ',' + @DivisionIDs + ',') > 0)
	and (isnull(@BusinessUnitIDs,'')='' OR CharIndex(',' + convert(varchar,stf.JobDepartment ) +',' ,  ',' + @BusinessUnitIDs + ',') > 0)
	and (isnull(@AreaName,'')='' OR SD.City like '%'+@AreaName+'%') 
	and (isnull(@ProvinceName,'')='' OR SD.Region like '%'+@ProvinceName+'%') 
	and (isnull(@FilterStaffIDs,'')='' OR CharIndex(',' + convert(varchar, stf.StaffID) +',' ,  ',' + @FilterStaffIDs + ',') > 0)

	AND (ISNULL(@DynamicWhere,'') = '' OR T.StaffID IS NOT NULL)
GROUP BY 
	stf.StaffID,
	stf.JobDepartment,
	stf.Departmentid,
	stf.DateModified,
	(isnull(stf.Firstname,'')+' '+ISNULL(stf.Surname,'')),
	dep.Value, 
	jobdep.Value ,
	SD.City,
	SD.Region,
	stf.StaffNum,
	stf.StaffPicture,
	stf.Firstname,
	stf.Surname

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
OFFSET     @Start ROWS       
FETCH NEXT @Length ROWS ONLY

END
GO