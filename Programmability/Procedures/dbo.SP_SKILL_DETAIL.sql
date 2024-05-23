SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
/*
	Created by			:	
	Created date		:	
	Last modified by	:	Werner Feyerabend
	Last modified		:	2024/05/21 16:16
	Changes				:	Partial rewrite of SP_Skill_Detail
*/

CREATE PROCEDURE [dbo].[SP_SKILL_DETAIL]
(
	@Start int,
	@Length int,
	@SortBy int ,
	@SortOrder varchar(8),
	@IsAdmin bit,
	@UserID int,
	@StaffIDs varchar(8000),
	@DivisionIDs nvarchar(1024),
	@BusinessUnitIDs nvarchar(1024),
	@AreaName nvarchar(128),
	@ProvinceName nvarchar(128),
	@IsDetail bit,
	@FilterStaffIDs varchar(8000),
	@DynamicWhere varchar(1024)
)
AS

BEGIN

----------------------Testing Params----------------------
/*
DECLARE @Start int = 0
DECLARE @Length int = 3000
DECLARE @SortBy int = 1
DECLARE @SortOrder nvarchar(8) = 'ASC'
DECLARE @IsAdmin bit = 1
DECLARE @UserID int = 1
DECLARE @StaffIDs varchar(8000) = ''-- '199376,199377,199378,199379,199380,199381,199382,199383,199384,199385,199386,199387'
DECLARE @DivisionIDs nvarchar(512) = ''
DECLARE @BusinessUnitIDs nvarchar(512) = ''
DECLARE @AreaName nvarchar(128) = ''
DECLARE @ProvinceName nvarchar(128) = ''
DECLARE @IsDetail bit = 0
DECLARE @FilterStaffIDs varchar(8000) = ''
DECLARE @DynamicWhere varchar(1024) = ' AND (KSTL2.Class = ''KeySkillType'' AND KSTL1.TempID = 23024 AND KSTL1.LookupID = 22606 AND USK.TotalDays < 365)'
*/
-------------------------------------------------------

IF OBJECT_ID(N'tempdb..#t') IS NOT NULL
BEGIN
	DROP TABLE #t
END

CREATE TABLE #t
(
	StaffID int,
	Class varchar(256),
	[Value] varchar(2048),
	LookupID int,
	TempID int,
	Experience int
)

DECLARE @DynamicSQL VARCHAR(2048) =
'
	INSERT INTO #t
	(
		StaffID, Class, [Value], LookupID, TempID, Experience
	)

	SELECT
		S.StaffID,
		KSTL2.Class As Class,
		KSTL1.[Value]  AS [Value],
		KSTL1.[LookupID] LookupID,
		KSTL1.TempID AS TempID,
		USK.TotalDays AS TotalDays
	FROM STAFF S
	LEFT JOIN 
	(
		SELECT
			StaffID, 
			SkillTypeID,
			SUM(TotalDays) AS TotalDays
		FROM UserSkill 
		WHERE ISNULL(TotalDays, 0) <> 0
		GROUP BY StaffID, SkillTypeID
	) USK
		ON S.StaffID = USK.StaffID
	LEFT JOIN (SELECT Class, [Value], TempID, LookupID FROM Lookup) KSTL1
		ON USK.SkillTypeID = KSTL1.LookupID
	LEFT JOIN (SELECT Class, [Value], LookupID FROM Lookup) KSTL2
		ON KSTL1.TempID = KSTL2.LookupID
	WHERE 
		KSTL1.[Value] IS NOT NULL --KSTL.Value
		--AND USK.StaffID IS NOT NULL
		--AND KSTL2.LookupID IS NOT NULL '
	+ ISNULL(@DynamicWhere, '')

EXEC(@DynamicSQL)

DECLARE @Count int = 0

SELECT 
	@Count = COUNT(S.StaffID)
FROM 
(
	SELECT
		stf.StaffID,
		stf.JobDepartment,
		stf.Departmentid,
		stf.DateModified,
		(isnull(stf.Firstname,'') + ' ' + ISNULL(stf.Surname,'')) as StaffName,
		SD.City as AreaName,
		SD.Region as ProvinceName,
		stf.StaffNum,
		'' as MatchSkillsList,
		stf.StaffPicture,
		stf.Firstname as FirstName,
		stf.Surname as Surname
	FROM Staff stf
	LEFT JOIN 
	(
		SELECT 
			S.STAFFID,
			(SELECT TOP 1 City FROM StaffAddress a WHERE (a.AddressType = 'Physical Address') AND a.StaffID = S.StaffID) AS City,
			(SELECT TOP 1 Region FROM StaffAddress a WHERE (a.AddressType = 'Physical Address') AND a.StaffID = S.StaffID) AS Region
		FROM Staff AS S
	) SD
		on stf.StaffID = SD.StaffID
	LEFT JOIN #t T
		ON T.StaffID = STF.StaffID
	WHERE stf.isActive = 1 
		AND	
		(
			(@IsAdmin = 1) 
			OR 
			(
				@IsAdmin=0 
				AND stf.StaffID in
				(
					SELECT StaffID 
					FROM Users 
					WHERE UserID = @UserID 
						OR UserID in 
						(
							SELECT UserID FROM onlineSkillApproval WHERE ForUserID=@UserID
						)
				)
			)
		)
		AND (isnull(@StaffIDs,'')='' OR CharIndex(',' + convert(varchar,stf.StaffID ) +',' ,  ',' + @StaffIDs + ',') > 0)
		AND (isnull(@DivisionIDs,'')='' OR CharIndex(',' + convert(varchar,stf.Departmentid ) +',' ,  ',' + @DivisionIDs + ',') > 0)
		AND (isnull(@BusinessUnitIDs,'')='' OR CharIndex(',' + convert(varchar,stf.JobDepartment ) +',' ,  ',' + @BusinessUnitIDs + ',') > 0)
		AND (isnull(@AreaName,'')='' OR SD.City LIKE '%'+@AreaName+'%')
		AND (isnull(@ProvinceName,'')='' OR SD.Region LIKE '%'+@ProvinceName+'%')
		AND (isnull(@FilterStaffIDs,'')='' OR CharIndex(',' + convert(varchar, stf.StaffID) +',' ,  ',' + @FilterStaffIDs + ',') > 0)
		AND (ISNULL(@DynamicWhere,'') = '' OR T.StaffID IS NOT NULL)
GROUP BY
	stf.StaffID,
	stf.JobDepartment,
	stf.Departmentid,
	stf.DateModified,
	(isnull(stf.Firstname, '') + ' ' + ISNULL(stf.Surname,'')),
	SD.City,
	SD.Region,
	stf.StaffNum,
	stf.StaffPicture,
	stf.Firstname,
	stf.Surname
)S


SELECT
	@Count AS 'RowCount',
	stf.StaffID,
	stf.JobDepartment,
	stf.Departmentid,
	stf.DateModified,
	(isnull(stf.Firstname,'')+' '+ISNULL(stf.Surname,'')) AS StaffName,
	dep.[Value] AS DeparmentName,
	jobdep.[Value] AS JobDepartmentName,
	SD.City AS AreaName,
	SD.Region as ProvinceName,
	stf.StaffNum,
	'' as MatchSkillsList,
	stf.StaffPicture,
	stf.Firstname as FirstName,
	stf.Surname as Surname,
	
	STUFF((SELECT distinct ',' + T.Value
FROM #t T
WHERE T.StaffID=stf.StaffID 
AND T.Class='KeySkillType'FOR XML PATH('')),1,1,'') AS KeySkills,
	STUFF((SELECT distinct ',' + T.Value
FROM #t T
WHERE T.StaffID=stf.StaffID 
AND T.Class='VerticalBusiness'FOR XML PATH('')),1,1,'') AS BusinessSkills,

STUFF((SELECT distinct ',' + T.Value
FROM #t T
WHERE T.StaffID=stf.StaffID AND T.Class='CertificationType'FOR XML PATH('')),1,1,'') AS QualificationsSkills,

STUFF((SELECT distinct ',' + T.Value
FROM #t T
WHERE T.StaffID=stf.StaffID AND T.Class='InternalTraining'FOR XML PATH('')),1,1,'') AS InternalTrainingSkills

FROM Staff stf
LEFT JOIN Lookup dep
	on stf.Departmentid = dep.LookupID
LEFT JOIN  Lookup jobdep
	on stf.JobDepartment = jobdep.LookupID
LEFT JOIN 
(
	SELECT 
		S.STAFFID,
		(
			SELECT TOP 1 
				City 
			FROM StaffAddress a 
			WHERE (a.AddressType = 'Physical Address') 
			AND a.StaffID = S.StaffID) AS City,
			(SELECT TOP 1 Region FROM StaffAddress a WHERE (a.AddressType = 'Physical Address') AND a.StaffID = S.StaffID
		) AS Region FROM Staff AS S
) SD
	on stf.StaffID = SD.StaffID
LEFT JOIN #t T
	ON T.StaffID = STF.StaffID
WHERE stf.isActive = 1
	AND 
	(
		(@IsAdmin = 1) 
		OR 
		(
			@IsAdmin = 0 
			AND stf.StaffID in 
			(
				SELECT 
					StaffID 
				FROM Users 
				WHERE UserID = @UserID 
					OR UserID in 
					(
						SELECT 
							UserID 
						FROM onlineSkillApproval 
						WHERE ForUserID=@UserID
					)
			)
		)
	)
	AND (isnull(@StaffIDs,'')='' OR CharIndex(',' + convert(varchar,stf.StaffID ) +',' ,  ',' + @StaffIDs + ',') > 0)
	AND (isnull(@DivisionIDs,'')='' OR CharIndex(',' + convert(varchar,stf.Departmentid ) +',' ,  ',' + @DivisionIDs + ',') > 0)
	AND (isnull(@BusinessUnitIDs,'')='' OR CharIndex(',' + convert(varchar,stf.JobDepartment ) +',' ,  ',' + @BusinessUnitIDs + ',') > 0)
	AND (isnull(@AreaName,'')='' OR SD.City LIKE '%'+@AreaName+'%')
	AND (isnull(@ProvinceName,'')='' OR SD.Region LIKE '%'+@ProvinceName+'%')
	AND (isnull(@FilterStaffIDs,'')='' OR CharIndex(',' + convert(varchar, stf.StaffID) +',' ,  ',' + @FilterStaffIDs + ',') > 0)	
	AND (ISNULL(@DynamicWhere,'') = '' OR T.StaffID IS NOT NULL)
GROUP BY
	stf.StaffID,
	stf.JobDepartment,
	stf.Departmentid,
	stf.DateModified,
	(isnull(stf.Firstname,'')+' '+ISNULL(stf.Surname,'')),
	dep.[Value],
	jobdep.[Value] ,
	SD.City,
	SD.Region,
	stf.StaffNum,
	stf.StaffPicture,
	stf.Firstname,
	stf.Surname
ORDER BY
CASE 
	WHEN @SortBy = 1 
	AND @SortOrder = 'ASC'
	THEN dep.[Value] 
END ASC,
CASE 
	WHEN @SortBy = 1 
	AND @SortOrder = 'DESC'
	THEN dep.[Value] 
END DESC,
CASE 
	WHEN @SortBy = 2 
	AND @SortOrder = 'ASC'
	THEN jobdep.[Value] 
END ASC,
CASE
	WHEN @SortBy = 2 
	AND @SortOrder = 'DESC'
	THEN jobdep. [Value] 
END DESC,
CASE 
	WHEN @SortBy = 3 
	AND @SortOrder = 'ASC'
	THEN (isnull(stf.Firstname,'') + ' ' + ISNULL(stf.Surname,'')) 
END ASC,
CASE 
	WHEN @SortBy = 3 
	AND @SortOrder = 'DESC'
	THEN (isnull(stf.Firstname,'') + ' ' + ISNULL(stf.Surname,'')) 
END DESC,
CASE 
	WHEN @SortBy = 4 
	AND @SortOrder = 'ASC'
	THEN stf.StaffNum 
END ASC,
CASE 
	WHEN @SortBy = 4 
	AND @SortOrder = 'DESC'
	THEN stf.StaffNum 
END DESC,
CASE 
	WHEN @SortBy = 5 
	AND @SortOrder = 'ASC'
	THEN SD.City 
END ASC,
CASE 
	WHEN @SortBy = 5 
	AND @SortOrder = 'DESC'
	THEN SD.City 
END DESC,
CASE 
	WHEN @SortBy = 6 
	AND @SortOrder = 'ASC'
	THEN SD.Region 
END ASC,
CASE 
	WHEN @SortBy = 6 
	AND @SortOrder = 'DESC'
	THEN SD.Region 
END DESC,
CASE 
	WHEN @SortBy = 7 
	AND @SortOrder = 'ASC'
	THEN stf.DateModified 
END ASC,
CASE 
	WHEN @SortBy = 7 
	AND @SortOrder = 'DESC'
	THEN stf.DateModified 
END DESC,
CASE 
	WHEN @SortBy = 0  
	THEN stf.DateModified 
END DESC

OFFSET @Start ROWS      
FETCH NEXT @Length ROWS ONLY

DROP TABLE #t

END
GO