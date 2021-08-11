SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_GetStaffBonusList]
(
	@Start AS INT,
	@Length AS INT,
	@SortColumn AS INT,
	@SortDir AS NVARCHAR(10),
	@DivisionIds AS NVARCHAR(MAX),
	@BusinessUnitIds AS NVARCHAR(MAX),
	@StaffName AS NVARCHAR(MAX),
	@OccuCat AS NVARCHAR(MAX),
	@OccuLevel AS NVARCHAR(MAX),
	@ReportCategory AS NVARCHAR(MAX),
	@Position AS NVARCHAR(MAX),
	@UserID AS INT,
	@IsAdmin AS BIT
)
AS


/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2018-11-05
Last modified by  :     BHAVESH DABHI
Last modified     :     2019-07-01
Comments          :     added filter for displaying only STI enabled staffs

***************************************************************************/

BEGIN
	DECLARE @totcount AS int;


IF(@IsAdmin = 1)
BEGIN
	SELECT * 
	FROM (
		SELECT ROW_NUMBER() OVER (ORDER BY --A.[StaffName]
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.[Division] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.[Division] END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.[BusinessUnit] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.[BusinessUnit] END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.[FirstName] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.[FirstName] END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.SurName END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.SurName END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.OccuCat END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.OccuCat END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.OccuLevel END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.OccuLevel END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.ReportCategory END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.ReportCategory END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.StaffNo END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.StaffNo END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.IDNumber END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.IDNumber END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.Position END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.Position END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.DateEmployed END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.DateEmployed END desc
										
									  ) AS 'RowNumber',  * 
		FROM (
			SELECT S.StaffID, ISNULL(D.Value, '') [Division],
				ISNULL(B.Value, '') [BusinessUnit], S.Firstname [FirstName], S.Surname [SurName],
				ISNULL(OC.Value,'') As [OccuCat],ISNULL(OL.Value,'') As [OccuLevel],S.StaffNum As [StaffNo],
				 ISNULL(S.IDNum, '') [IDNumber],ISNULL(RC.Value,'') As [ReportCategory],
				ISNULL(P.Value, '') [Position], ISNULL(CONVERT(VARCHAR, S.DateEmployed, 103), '') [DateEmployed]
				,ISNULL((select Top 1 'Y' as Approve from PerformanceBonuses where StaffID = S.StaffID and IsApproved is not null), null) [Approved]
				,ISNULL((select Top 1 1 As IsApprovedCount from PerformanceBonuses where StaffID = S.StaffID and IsApproved is null), 0) [IsApprovedCount]
				,ISNULL((select SUM(FinalNetBonusAmount) from PerformanceBonuses where StaffID = S.StaffID and IsApproved = 1 group by StaffID), 0) [TotalBonus]
				,S.StaffPicture
				,SUBSTRING(ISNULL(S.Firstname,''),1,1) + SUBSTRING(ISNULL(S.Surname,''),1,1) as StaffInitial
			FROM Staff S
			LEFT JOIN Users u ON S.StaffID = u.StaffID
			LEFT JOIN [Lookup] D ON S.Departmentid = D.LookupID
			LEFT JOIN [Lookup] B ON S.JobDepartment = B.LookupID
			LEFT JOIN [Lookup] P ON S.position = P.LookupID
			LEFT JOIN [Lookup] OC ON s.OccCat = OC.LookupID
			LEFT JOIN [Lookup] OL ON s.OccLevel = OL.LookupID
			LEFT JOIN [Lookup] RC ON s.ProjectReportCategoryID = RC.LookupID
			WHERE S.isActive=1 AND S.STIPerc = 1
			AND (@DivisionIds = '0' OR CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0) 
			AND (@BusinessUnitIds = '0' OR  CharIndex(',' + convert(varchar, S.JobDepartment) +',' ,  ',' + @BusinessUnitIds + ',') > 0) 
			AND (@StaffName IS NULL OR (S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%' OR S.StaffNum LIKE '%'+ @StaffName +'%' OR S.NickName LIKE '%'+ @StaffName +'%')) 
			AND (@Position = '0' OR CharIndex(',' + convert(varchar, P.LookupID) + ',' ,  ',' + @Position + ',') > 0) 
			AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, OC.LookupID) + ',' ,  ',' + @OccuCat  + ',') > 0) 
			AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, OL.LookupID) + ',' ,  ',' + @OccuLevel + ',') > 0)
			AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
		) B
	) C
	WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start) OR @Length = -1);

	SELECT COUNT(S.StaffID)
	FROM Staff S
	LEFT JOIN Users u ON S.StaffID = u.StaffID
	WHERE S.isActive = 1 AND S.STIPerc = 1
	AND (@DivisionIds = '0' OR CharIndex(',' + convert(varchar, S.Departmentid) + ',' ,  ',' + @DivisionIds + ',') > 0) 
	AND (@BusinessUnitIds = '0' OR  CharIndex(',' + convert(varchar, S.JobDepartment) + ',' , ',' + @BusinessUnitIds + ',') > 0) 
	AND (@StaffName IS NULL OR (S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%' OR S.StaffNum LIKE '%'+ @StaffName +'%' OR S.NickName LIKE '%'+ @StaffName +'%')) 
	AND (@Position = '0' OR CharIndex(',' + convert(varchar, S.position) + ',' ,  ',' + @Position + ',') > 0)
	AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, S.OccCat) + ',' ,  ',' + @OccuCat  + ',') > 0)
	AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, S.OccLevel) + ',' ,  ',' + @OccuLevel + ',') > 0)
	AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)

SET @totcount =	(SELECT COUNT(S.StaffID)
					FROM Staff S
					LEFT JOIN Users u ON S.StaffID = u.StaffID
					WHERE S.isActive = 1 AND S.STIPerc = 1
					AND S.StaffID NOT IN (SELECT StaffID FROM PerformanceBonuses)
					AND (@DivisionIds = '0' OR CharIndex(',' + convert(varchar, S.Departmentid) + ',' ,  ',' + @DivisionIds + ',') > 0) 
					AND (@BusinessUnitIds = '0' OR  CharIndex(',' + convert(varchar, S.JobDepartment) + ',' , ',' + @BusinessUnitIds + ',') > 0) 
					AND (@StaffName IS NULL OR (S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%' OR S.StaffNum LIKE '%'+ @StaffName +'%' OR S.NickName LIKE '%'+ @StaffName +'%')) 
					AND (@Position = '0' OR CharIndex(',' + convert(varchar, S.position) + ',' ,  ',' + @Position + ',') > 0)
					AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, S.OccCat) + ',' ,  ',' + @OccuCat  + ',') > 0)
					AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, S.OccLevel) + ',' ,  ',' + @OccuLevel + ',') > 0)
					AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
				);

	SELECT A.*
	FROM (
		select 
			SUM(Case when IsApproved IS NULL THEN 1 ELSE 0 END) AS PENDING
			, SUM(Case when IsApproved IS NULL THEN 1 ELSE 0 END) AS PENDINGINC
			, SUM(Case when IsApproved IS NULL THEN ISNULL(FinalNetBonusAmount,0) ELSE 0 END) AS PENDINGTOT
			, SUM(Case when IsApproved = 0 THEN 1 ELSE 0 END) AS DECLINE
			, SUM(Case when IsApproved = 1 THEN 1 ELSE 0 END) AS APPROVE
			, SUM(Case when IsApproved = 1 THEN 1 ELSE 0 END) AS APPROVEINC
			, SUM(Case when IsApproved = 1 THEN ISNULL(FinalNetBonusAmount,0) ELSE 0 END) AS APPROVETOT
			, @totcount AS NotStarted
		FROM PerformanceBonuses p 
		join Staff s on p.StaffID = s.StaffID
		where
		s.isActive = 1 AND S.STIPerc = 1
					AND (@DivisionIds = '0' OR CharIndex(',' + convert(varchar, S.Departmentid) + ',' ,  ',' + @DivisionIds + ',') > 0) 
					AND (@BusinessUnitIds = '0' OR  CharIndex(',' + convert(varchar, S.JobDepartment) + ',' , ',' + @BusinessUnitIds + ',') > 0) 
					AND (@StaffName IS NULL OR (S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%' OR S.StaffNum LIKE '%'+ @StaffName +'%' OR S.NickName LIKE '%'+ @StaffName +'%')) 
					AND (@Position = '0' OR CharIndex(',' + convert(varchar, s.position) + ',' ,  ',' + @Position + ',') > 0) 
					AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, s.OccCat) + ',' ,  ',' + @OccuCat  + ',') > 0) 
					AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, s.OccLevel) + ',' ,  ',' + @OccuLevel + ',') > 0)
					AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
	) A;
END
ELSE
BEGIN
	SELECT * 
	FROM (
		SELECT ROW_NUMBER() OVER (ORDER BY --A.[StaffName]
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.[Division] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.[Division] END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.[BusinessUnit] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.[BusinessUnit] END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.[FirstName] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.[FirstName] END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.SurName END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.SurName END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.OccuCat END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.OccuCat END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.OccuLevel END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.OccuLevel END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.ReportCategory END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.ReportCategory END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.StaffNo END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.StaffNo END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.IDNumber END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.IDNumber END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.Position END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.Position END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.DateEmployed END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.DateEmployed END desc
									  ) AS 'RowNumber',  * 
		FROM (
			SELECT S.StaffID, ISNULL(D.Value, '') [Division],
				ISNULL(B.Value, '') [BusinessUnit], S.Firstname [FirstName], S.Surname [SurName],
				ISNULL(OC.Value,'') As [OccuCat],ISNULL(OL.Value,'') As [OccuLevel],S.StaffNum As [StaffNo],
				 ISNULL(S.IDNum, '') [IDNumber],ISNULL(RC.Value,'') As [ReportCategory],
				ISNULL(P.Value, '') [Position], ISNULL(CONVERT(VARCHAR, S.DateEmployed, 103), '') [DateEmployed]
				,ISNULL((select Top 1 'Y' as Approve from PerformanceBonuses where StaffID = S.StaffID and IsApproved is not null), null) [Approved]
				,ISNULL((select Top 1 1 As IsApprovedCount from PerformanceBonuses where StaffID = S.StaffID and IsApproved is null), 0) [IsApprovedCount]
				,ISNULL((select SUM(FinalNetBonusAmount) from PerformanceBonuses where StaffID = S.StaffID and IsApproved = 1 group by StaffID), 0) [TotalBonus]
				,S.StaffPicture
				,SUBSTRING(ISNULL(S.Firstname,''),1,1) + SUBSTRING(ISNULL(S.Surname,''),1,1) as StaffInitial
			FROM Staff S
			LEFT JOIN Users u ON S.StaffID = u.StaffID
			LEFT JOIN PerformanceMgmtTeam pmt ON u.UserID = pmt.UserID
			LEFT JOIN [Lookup] D ON S.Departmentid = D.LookupID
			LEFT JOIN [Lookup] B ON S.JobDepartment = B.LookupID
			LEFT JOIN [Lookup] P ON S.position = P.LookupID
			LEFT JOIN [Lookup] OC ON s.OccCat = OC.LookupID
			LEFT JOIN [Lookup] OL ON s.OccLevel = OL.LookupID
			LEFT JOIN [Lookup] RC ON s.ProjectReportCategoryID = RC.LookupID
			WHERE S.isActive=1 AND S.STIPerc = 1
			AND pmt.ProviderUserID = @UserID AND ModuleType = 2
			AND (@DivisionIds = '0' OR CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0) 
			AND (@BusinessUnitIds = '0' OR  CharIndex(',' + convert(varchar, S.JobDepartment) +',' ,  ',' + @BusinessUnitIds + ',') > 0) 
			AND (@StaffName IS NULL OR (S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%' OR S.StaffNum LIKE '%'+ @StaffName +'%' OR S.NickName LIKE '%'+ @StaffName +'%')) 
			
			AND (@Position = '0' OR CharIndex(',' + convert(varchar, P.LookupID) + ',' ,  ',' + @Position + ',') > 0) 
			AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, OC.LookupID) + ',' ,  ',' + @OccuCat  + ',') > 0) 
			AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, OL.LookupID) + ',' ,  ',' + @OccuLevel + ',') > 0)
			AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
		) B
	) C
	WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start) OR @Length = -1);

	SELECT COUNT(S.StaffID)
	FROM Staff S
	LEFT JOIN Users u ON S.StaffID = u.StaffID
	LEFT JOIN PerformanceMgmtTeam pmt ON u.UserID = pmt.UserID
	WHERE S.isActive = 1 AND S.STIPerc = 1
	AND pmt.ProviderUserID = @UserID AND ModuleType = 2
	AND (@DivisionIds = '0' OR CharIndex(',' + convert(varchar, S.Departmentid) + ',' ,  ',' + @DivisionIds + ',') > 0) 
	AND (@BusinessUnitIds = '0' OR  CharIndex(',' + convert(varchar, S.JobDepartment) + ',' , ',' + @BusinessUnitIds + ',') > 0) 
	AND (@StaffName IS NULL OR (S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%' OR S.StaffNum LIKE '%'+ @StaffName +'%' OR S.NickName LIKE '%'+ @StaffName +'%')) 
	AND (@Position = '0' OR CharIndex(',' + convert(varchar, S.position) + ',' ,  ',' + @Position + ',') > 0)
	AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, S.OccCat) + ',' ,  ',' + @OccuCat  + ',') > 0)
	AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, S.OccLevel) + ',' ,  ',' + @OccuLevel + ',') > 0)
	AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)

SET @totcount =	(SELECT COUNT(S.StaffID)
					FROM Staff S
					LEFT JOIN Users u ON S.StaffID = u.StaffID
					LEFT JOIN PerformanceMgmtTeam pmt ON u.UserID = pmt.UserID
					WHERE S.isActive = 1 AND S.STIPerc = 1
					AND pmt.ProviderUserID = @UserID AND ModuleType = 2
					AND S.StaffID NOT IN (SELECT StaffID FROM PerformanceBonuses)
					AND (@DivisionIds = '0' OR CharIndex(',' + convert(varchar, S.Departmentid) + ',' ,  ',' + @DivisionIds + ',') > 0) 
					AND (@BusinessUnitIds = '0' OR  CharIndex(',' + convert(varchar, S.JobDepartment) + ',' , ',' + @BusinessUnitIds + ',') > 0) 
					AND (@StaffName IS NULL OR (S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%' OR S.StaffNum LIKE '%'+ @StaffName +'%' OR S.NickName LIKE '%'+ @StaffName +'%')) 
					
					AND (@Position = '0' OR CharIndex(',' + convert(varchar, S.position) + ',' ,  ',' + @Position + ',') > 0)
					AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, S.OccCat) + ',' ,  ',' + @OccuCat  + ',') > 0)
					AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, S.OccLevel) + ',' ,  ',' + @OccuLevel + ',') > 0)
					AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
				);

	SELECT A.*
	FROM (
		select 
			SUM(Case when IsApproved IS NULL THEN 1 ELSE 0 END) AS PENDING
			, SUM(Case when IsApproved IS NULL THEN 1 ELSE 0 END) AS PENDINGINC
			, SUM(Case when IsApproved IS NULL THEN ISNULL(FinalNetBonusAmount,0) ELSE 0 END) AS PENDINGTOT
			, SUM(Case when IsApproved = 0 THEN 1 ELSE 0 END) AS DECLINE
			, SUM(Case when IsApproved = 1 THEN 1 ELSE 0 END) AS APPROVE
			, SUM(Case when IsApproved = 1 THEN 1 ELSE 0 END) AS APPROVEINC
			, SUM(Case when IsApproved = 1 THEN ISNULL(FinalNetBonusAmount,0) ELSE 0 END) AS APPROVETOT
			, @totcount AS NotStarted
		FROM PerformanceBonuses p 
		join Staff s on p.StaffID = s.StaffID
		JOIN Users u ON s.StaffID = u.StaffID
		JOIN PerformanceMgmtTeam pmt ON u.UserID = pmt.UserID
		where
		s.isActive = 1 AND S.STIPerc = 1
		AND pmt.ProviderUserID = @UserID AND ModuleType = 2
					AND (@DivisionIds = '0' OR CharIndex(',' + convert(varchar, S.Departmentid) + ',' ,  ',' + @DivisionIds + ',') > 0) 
					AND (@BusinessUnitIds = '0' OR  CharIndex(',' + convert(varchar, S.JobDepartment) + ',' , ',' + @BusinessUnitIds + ',') > 0) 
					AND (@StaffName IS NULL OR (S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%' OR S.StaffNum LIKE '%'+ @StaffName +'%' OR S.NickName LIKE '%'+ @StaffName +'%')) 
					AND (@Position = '0' OR CharIndex(',' + convert(varchar, s.position) + ',' ,  ',' + @Position + ',') > 0) 
					AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, s.OccCat) + ',' ,  ',' + @OccuCat  + ',') > 0) 
					AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, s.OccLevel) + ',' ,  ',' + @OccuLevel + ',') > 0)
					AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
	) A;
END
END
SET ANSI_NULLS ON
GO