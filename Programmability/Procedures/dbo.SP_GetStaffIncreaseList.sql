SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_GetStaffIncreaseList]
(
@Start AS INT,
@Length AS INT,
@SortColumn AS INT,
@SortDir AS NVARCHAR(10),
@DivisionIds AS NVARCHAR(MAX),
@BusinessUnitIds AS NVARCHAR(MAX),
@StaffNameNumber AS NVARCHAR(MAX),
--@StaffName AS NVARCHAR(MAX),
--@StaffNumber AS NVARCHAR(MAX),
@OccuCat AS NVARCHAR(MAX),
@OccuLevel AS NVARCHAR(MAX),
@ReportCategory as NVARCHAR(MAX),
@Position AS NVARCHAR(MAX),
@UserID AS INT,
@IsAdmin AS BIT
)
AS

/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2018-11-03
Last modified by  :     BHAVESH DABHI
Last modified     :     2019-07-09
Comments          :     Removed the STI condition

***************************************************************************/

BEGIN
DECLARE @totcount AS int;

IF(@IsAdmin = 1)
BEGIN
	SELECT * FROM (
	SELECT ROW_NUMBER() OVER (
	ORDER BY
	CASE WHEN ISNULL(@SortDir,'') = '' THEN S.Firstname END,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN D.Value END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN D.Value END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.Value END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.Value END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN S.Firstname END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN S.Firstname END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN S.Surname END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN S.Surname END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN OC.Value END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN OC.Value END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN OL.Value END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN OL.Value END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN S.StaffNum END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN S.StaffNum END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN S.IDNum END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN S.IDNum END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN P.Value END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN P.Value END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN S.DateEmployed END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN S.DateEmployed END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN RC.Value END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN RC.Value END desc
	) [RowNumber],
	S.StaffID
	,ISNULL(D.Value, '') [Division]
	,ISNULL(B.Value, '') [BusinessUnit]
	,S.Firstname [FirstName]
	,S.Surname [SurName]
	,ISNULL(OC.Value,'') As [OccuCat]
	,ISNULL(OL.Value,'') As [OccuLevel]
	,ISNULL(RC.Value,'') As [ReportCategory]
	,S.StaffNum As [StaffNo]
	,ISNULL(S.IDNum, '') [IDNumber]
	,ISNULL(P.Value, '') [Position]
	,ISNULL(CONVERT(VARCHAR, S.DateEmployed, 103), '') [DateEmployed]
	,ISNULL((select Top 1 'Y' as Approve from StaffPayIncrease where StaffID = S.StaffID and IsApproved is not null order by StaffPayIncreaseID desc), null) [Approved]
	,ISNULL((select Top 1 1 As IsApprovedCount from StaffPayIncrease where StaffID = S.StaffID and IsApproved is null order by StaffPayIncreaseID desc), 0) [IsApprovedCount],
	S.StaffPicture,
	SUBSTRING(ISNULL(S.Firstname,''),1,1) + SUBSTRING(ISNULL(S.Surname,''),1,1) as StaffInitial
	FROM Staff S
	LEFT JOIN [Lookup] D ON S.Departmentid = D.LookupID
	LEFT JOIN [Lookup] B ON S.JobDepartment = B.LookupID
	LEFT JOIN [Lookup] P ON S.position = P.LookupID
	LEFT JOIN [Lookup] OC ON s.OccCat = OC.LookupID
	LEFT JOIN [Lookup] OL ON s.OccLevel = OL.LookupID
	LEFT JOIN [Lookup] RC ON s.ProjectReportCategoryID = RC.LookupID
	WHERE S.isActive=1
	and (@DivisionIds = '0' OR  CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0)
	AND (@BusinessUnitIds = '0' OR  CharIndex(',' + convert(varchar, S.JobDepartment) +',' ,  ',' + @BusinessUnitIds + ',') > 0)
	AND (@StaffNameNumber IS NULL OR S.Firstname + ' ' + S.Surname LIKE '%' + @StaffNameNumber + '%' OR S.StaffNum LIKE '%'+ @StaffNameNumber +'%' OR S.NickName LIKE '%'+ @StaffNameNumber +'%')
	--AND (@StaffName IS NULL OR S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%')
	--AND (@StaffNumber IS NULL OR S.StaffNum LIKE '%'+ @StaffNumber +'%')
	AND (@Position = '0' OR CharIndex(',' + convert(varchar, P.LookupID) + ',' ,  ',' + @Position + ',') > 0)
	AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, OC.LookupID) + ',' ,  ',' + @OccuCat  + ',') > 0)
	AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, OL.LookupID) + ',' ,  ',' + @OccuLevel + ',') > 0)
	AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
	) A
	WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start) OR @Length = -1);
	
	
	SELECT COUNT(S.StaffID) AS CNT
	FROM Staff S
	WHERE S.isActive=1
	AND (@DivisionIds = '0' OR  CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0)
	AND (@BusinessUnitIds = '0' OR  CharIndex(',' + convert(varchar, S.JobDepartment) +',' ,  ',' + @BusinessUnitIds + ',') > 0)
	AND (@StaffNameNumber IS NULL OR S.Firstname + ' ' + S.Surname LIKE '%' + @StaffNameNumber + '%' OR S.StaffNum LIKE '%'+ @StaffNameNumber +'%' OR S.NickName LIKE '%'+ @StaffNameNumber +'%')
	--AND (@StaffName IS NULL OR S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%')
	--AND (@StaffNumber IS NULL OR S.StaffNum LIKE '%'+ @StaffNumber +'%')
	AND (@Position = '0' OR CharIndex(',' + convert(varchar, S.position) + ',' ,  ',' + @Position + ',') > 0)
	AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, S.OccCat) + ',' ,  ',' + @OccuCat  + ',') > 0)
	AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, S.OccLevel) + ',' ,  ',' + @OccuLevel + ',') > 0)
	AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
	
	set @totcount = (
	SELECT COUNT(S.StaffID) AS CNT
	FROM Staff S
	WHERE S.isActive=1
	AND s.StaffID not in (select StaffID from StaffPayIncrease)
	AND (@DivisionIds = '0' OR  CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0)
	AND (@BusinessUnitIds = '0' OR  CharIndex(',' + convert(varchar, S.JobDepartment) +',' ,  ',' + @BusinessUnitIds + ',') > 0)
	AND (@StaffNameNumber IS NULL OR S.Firstname + ' ' + S.Surname LIKE '%' + @StaffNameNumber + '%' OR S.StaffNum LIKE '%'+ @StaffNameNumber +'%' OR S.NickName LIKE '%'+ @StaffNameNumber +'%')
	AND (@Position = '0' OR CharIndex(',' + convert(varchar, S.position) + ',' ,  ',' + @Position + ',') > 0)
	AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, S.OccCat) + ',' ,  ',' + @OccuCat  + ',') > 0)
	AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, S.OccLevel) + ',' ,  ',' + @OccuLevel + ',') > 0)
	AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
	);
	
	SELECT A.*
	from (
	select
	ISNULL(SUM(Case when IsApproved IS NULL THEN 1 ELSE 0 END),0) AS PENDING
	, ISNULL(SUM(Case when IsApproved IS NULL AND ISNULL(NewProposedTFCE,0) > ISNULL(NewTFCE,0) THEN 1 ELSE 0 END),0) AS PENDINGINC
	, ISNULL(SUM(Case when IsApproved IS NULL AND ISNULL(NewProposedTFCE,0) > ISNULL(NewTFCE,0) THEN ISNULL(NewProposedTFCE,0) ELSE 0 END),0) AS PENDINGTOT
	, ISNULL(SUM(Case when IsApproved = 0 THEN 1 ELSE 0 END),0) AS DECLINE
	, ISNULL(SUM(Case when IsApproved = 1 THEN 1 ELSE 0 END),0) AS APPROVE
	, ISNULL(SUM(Case when IsApproved = 1  AND ISNULL(NewProposedTFCE,0) > ISNULL(NewTFCE,0) THEN 1 ELSE 0 END),0) AS APPROVEINC
	, ISNULL(SUM(Case when IsApproved = 1  AND ISNULL(NewProposedTFCE,0) > ISNULL(NewTFCE,0) THEN ISNULL(NewProposedTFCE,0) ELSE 0 END),0) AS APPROVETOT
	, @totcount AS NotStarted
	from StaffPayIncrease p
	join Staff s on p.StaffID = s.StaffID
	where
		s.isActive = 1
		AND (@DivisionIds = '0' OR  CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0)
		AND (@BusinessUnitIds = '0' OR  CharIndex(',' + convert(varchar, S.JobDepartment) +',' ,  ',' + @BusinessUnitIds + ',') > 0)
		AND (@StaffNameNumber IS NULL OR S.Firstname + ' ' + S.Surname LIKE '%' + @StaffNameNumber + '%' OR S.StaffNum LIKE '%'+ @StaffNameNumber +'%' OR S.NickName LIKE '%'+ @StaffNameNumber +'%')
		--AND (@StaffName IS NULL OR S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%')
		--AND (@StaffNumber IS NULL OR S.StaffNum LIKE '%'+ @StaffNumber +'%')
		AND (@Position = '0' OR CharIndex(',' + convert(varchar, S.position) + ',' ,  ',' + @Position + ',') > 0)
		AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, S.OccCat) + ',' ,  ',' + @OccuCat  + ',') > 0)
		AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, S.OccLevel) + ',' ,  ',' + @OccuLevel + ',') > 0)
		AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
	) A;

END
ELSE
BEGIN
	SELECT * FROM 
	(
	SELECT ROW_NUMBER() OVER ( ORDER BY
								CASE WHEN ISNULL(@SortDir,'') = '' THEN S.Firstname END,
								CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN D.Value END,
								CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN D.Value END desc,
								CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.Value END,
								CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.Value END desc,
								CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN S.Firstname END,
								CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN S.Firstname END desc,
								CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN S.Surname END,
								CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN S.Surname END desc,
								CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN OC.Value END,
								CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN OC.Value END desc,
								CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN OL.Value END,
								CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN OL.Value END desc,
								CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN S.StaffNum END,
								CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN S.StaffNum END desc,
								CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN S.IDNum END,
								CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN S.IDNum END desc,
								CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN P.Value END,
								CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN P.Value END desc,
								CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN S.DateEmployed END,
								CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN S.DateEmployed END desc,
								CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN RC.Value END,
								CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN RC.Value END desc
								) [RowNumber],
			S.StaffID
			,ISNULL(D.Value, '') [Division]
			,ISNULL(B.Value, '') [BusinessUnit]
			,S.Firstname [FirstName]
			,S.Surname [SurName]
			,ISNULL(OC.Value,'') As [OccuCat]
			,ISNULL(OL.Value,'') As [OccuLevel]
			,ISNULL(RC.Value,'') As [ReportCategory]
			,S.StaffNum As [StaffNo]
			,ISNULL(S.IDNum, '') [IDNumber]
			,ISNULL(P.Value, '') [Position]
			,ISNULL(CONVERT(VARCHAR, S.DateEmployed, 103), '') [DateEmployed]
			,ISNULL((select Top 1 'Y' as Approve from StaffPayIncrease where StaffID = S.StaffID and IsApproved is not null order by StaffPayIncreaseID desc), null) [Approved]
			,ISNULL((select Top 1 1 As IsApprovedCount from StaffPayIncrease where StaffID = S.StaffID and IsApproved is null order by StaffPayIncreaseID desc), 0) [IsApprovedCount],
			S.StaffPicture,
			SUBSTRING(ISNULL(S.Firstname,''),1,1) + SUBSTRING(ISNULL(S.Surname,''),1,1) as StaffInitial
			FROM Staff S
			LEFT JOIN Users u ON S.StaffID = u.StaffID
			LEFT JOIN PerformanceMgmtTeam pmt ON u.UserID = pmt.UserID
			LEFT JOIN [Lookup] D ON S.Departmentid = D.LookupID
			LEFT JOIN [Lookup] B ON S.JobDepartment = B.LookupID
			LEFT JOIN [Lookup] P ON S.position = P.LookupID
			LEFT JOIN [Lookup] OC ON s.OccCat = OC.LookupID
			LEFT JOIN [Lookup] OL ON s.OccLevel = OL.LookupID
			LEFT JOIN [Lookup] RC ON s.ProjectReportCategoryID = RC.LookupID
			WHERE S.isActive=1
			AND pmt.ProviderUserID = @UserID AND ModuleType = 2
			and (@DivisionIds = '0' OR  CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0)
			AND (@BusinessUnitIds = '0' OR  CharIndex(',' + convert(varchar, S.JobDepartment) +',' ,  ',' + @BusinessUnitIds + ',') > 0)
			AND (@StaffNameNumber IS NULL OR S.Firstname + ' ' + S.Surname LIKE '%' + @StaffNameNumber + '%' OR S.StaffNum LIKE '%'+ @StaffNameNumber +'%' OR S.NickName LIKE '%'+ @StaffNameNumber +'%')
			--AND (@StaffName IS NULL OR S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%')
			--AND (@StaffNumber IS NULL OR S.StaffNum LIKE '%'+ @StaffNumber +'%')
			AND (@Position = '0' OR CharIndex(',' + convert(varchar, P.LookupID) + ',' ,  ',' + @Position + ',') > 0)
			AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, OC.LookupID) + ',' ,  ',' + @OccuCat  + ',') > 0)
			AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, OL.LookupID) + ',' ,  ',' + @OccuLevel + ',') > 0)
			AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
	) A
	WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start) OR @Length = -1);
	
	
	SELECT COUNT(S.StaffID) AS CNT
	FROM Staff S
	LEFT JOIN Users u ON S.StaffID = u.StaffID
	LEFT JOIN PerformanceMgmtTeam pmt ON u.UserID = pmt.UserID
	WHERE S.isActive=1
	AND pmt.ProviderUserID = @UserID AND ModuleType = 2
	AND (@DivisionIds = '0' OR  CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0)
	AND (@BusinessUnitIds = '0' OR  CharIndex(',' + convert(varchar, S.JobDepartment) +',' ,  ',' + @BusinessUnitIds + ',') > 0)
	AND (@StaffNameNumber IS NULL OR S.Firstname + ' ' + S.Surname LIKE '%' + @StaffNameNumber + '%' OR S.StaffNum LIKE '%'+ @StaffNameNumber +'%' OR S.NickName LIKE '%'+ @StaffNameNumber +'%')
	--AND (@StaffName IS NULL OR S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%')
	--AND (@StaffNumber IS NULL OR S.StaffNum LIKE '%'+ @StaffNumber +'%')
	AND (@Position = '0' OR CharIndex(',' + convert(varchar, S.position) + ',' ,  ',' + @Position + ',') > 0)
	AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, S.OccCat) + ',' ,  ',' + @OccuCat  + ',') > 0)
	AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, S.OccLevel) + ',' ,  ',' + @OccuLevel + ',') > 0);
	
	set @totcount = (
	SELECT COUNT(S.StaffID) AS CNT
	FROM Staff S
	LEFT JOIN Users u ON S.StaffID = u.StaffID
	LEFT JOIN PerformanceMgmtTeam pmt ON u.UserID = pmt.UserID
	WHERE S.isActive=1
	AND pmt.ProviderUserID = @UserID AND ModuleType = 2
	AND s.StaffID not in (select StaffID from StaffPayIncrease)
	AND (@DivisionIds = '0' OR  CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0)
	AND (@BusinessUnitIds = '0' OR  CharIndex(',' + convert(varchar, S.JobDepartment) +',' ,  ',' + @BusinessUnitIds + ',') > 0)
	AND (@StaffNameNumber IS NULL OR S.Firstname + ' ' + S.Surname LIKE '%' + @StaffNameNumber + '%' OR S.StaffNum LIKE '%'+ @StaffNameNumber +'%' OR S.NickName LIKE '%'+ @StaffNameNumber +'%')
	--AND (@StaffName IS NULL OR S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%')
	--AND (@StaffNumber IS NULL OR S.StaffNum LIKE '%'+ @StaffNumber +'%')
	AND (@Position = '0' OR CharIndex(',' + convert(varchar, S.position) + ',' ,  ',' + @Position + ',') > 0)
	AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, S.OccCat) + ',' ,  ',' + @OccuCat  + ',') > 0)
	AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, S.OccLevel) + ',' ,  ',' + @OccuLevel + ',') > 0)
	AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
	);
	
	SELECT A.*
	from (
	select
	ISNULL(SUM(Case when IsApproved IS NULL THEN 1 ELSE 0 END),0) AS PENDING
	, ISNULL(SUM(Case when IsApproved IS NULL AND ISNULL(NewProposedTFCE,0) > ISNULL(NewTFCE,0) THEN 1 ELSE 0 END),0) AS PENDINGINC
	, ISNULL(SUM(Case when IsApproved IS NULL AND ISNULL(NewProposedTFCE,0) > ISNULL(NewTFCE,0) THEN ISNULL(NewProposedTFCE,0) ELSE 0 END),0) AS PENDINGTOT
	, ISNULL(SUM(Case when IsApproved = 0 THEN 1 ELSE 0 END),0) AS DECLINE
	, ISNULL(SUM(Case when IsApproved = 1 THEN 1 ELSE 0 END),0) AS APPROVE
	, ISNULL(SUM(Case when IsApproved = 1  AND ISNULL(NewProposedTFCE,0) > ISNULL(NewTFCE,0) THEN 1 ELSE 0 END),0) AS APPROVEINC
	, ISNULL(SUM(Case when IsApproved = 1  AND ISNULL(NewProposedTFCE,0) > ISNULL(NewTFCE,0) THEN ISNULL(NewProposedTFCE,0) ELSE 0 END),0) AS APPROVETOT
	, @totcount AS NotStarted
	from StaffPayIncrease p
	join Staff s on p.StaffID = s.StaffID
	JOIN Users u ON s.StaffID = u.StaffID
	JOIN PerformanceMgmtTeam pmt ON u.UserID = pmt.UserID
	where
		s.isActive = 1
		AND pmt.ProviderUserID = @UserID AND ModuleType = 2
		AND (@DivisionIds = '0' OR  CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0)
		AND (@BusinessUnitIds = '0' OR  CharIndex(',' + convert(varchar, S.JobDepartment) +',' ,  ',' + @BusinessUnitIds + ',') > 0)
		AND (@StaffNameNumber IS NULL OR S.Firstname + ' ' + S.Surname LIKE '%' + @StaffNameNumber + '%' OR S.StaffNum LIKE '%'+ @StaffNameNumber +'%' OR S.NickName LIKE '%'+ @StaffNameNumber +'%')
		--AND (@StaffName IS NULL OR S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%')
		--AND (@StaffNumber IS NULL OR S.StaffNum LIKE '%'+ @StaffNumber +'%')
		AND (@Position = '0' OR CharIndex(',' + convert(varchar, S.position) + ',' ,  ',' + @Position + ',') > 0)
		AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, S.OccCat) + ',' ,  ',' + @OccuCat  + ',') > 0)
		AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, S.OccLevel) + ',' ,  ',' + @OccuLevel + ',') > 0)
		AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
	) A;
END
END
GO