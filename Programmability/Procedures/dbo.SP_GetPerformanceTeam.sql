SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetPerformanceTeam]
(
	@Start AS INT,
	@Length AS INT,
	@SortColumn AS INT,
	@SortDir AS NVARCHAR(10),
	@DivisionIds AS NVARCHAR(MAX),
	@StaffName AS NVARCHAR(MAX),
	@OccuCat AS NVARCHAR(MAX),
	@OccuLevel AS NVARCHAR(MAX),
	@ContractType AS NVARCHAR(MAX),
	@Position AS NVARCHAR(MAX),
	@ReportCategory AS NVARCHAR(MAX),
	@UserID AS INT,
	@IsAdmin AS BIT,
	@IsPerformanceContractAdmin AS BIT,
	@IsSelected AS BIT,
	@ModuleType AS INT,
	@LoggedInUser AS INT,
	@DepartmentCode AS NVARCHAR(MAX),
	@Cycle AS NVARCHAR(MAX),
	@StaffStatus as INT,
	@IsPerformanceContractManager AS BIT
)
AS


/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2018-11-05
Last modified by  :     BHAVESH DABHI
Last modified     :     2024-09-30
Comments          :     Changed the condition to display team member on manager login

***************************************************************************/

BEGIN

IF (@IsAdmin = 1)
BEGIN
	SELECT * 
	FROM (
		SELECT COUNT (*) OVER () AS ROW_COUNT, ROW_NUMBER() OVER (ORDER BY --A.[StaffName]
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.[Division] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.[Division] END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.StaffName END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.StaffName END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.FullName END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.FullName END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.OccuCat END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.OccuCat END desc,										
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.OccuLevel END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.OccuLevel END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.Manager END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.Manager END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.Position END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.Position END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.PerformanceContract END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.PerformanceContract END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.InterimReview END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.InterimReview END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.FinalReview END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.FinalReview END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.ContractPeriod END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.ContractPeriod END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.ReportCategory END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.ReportCategory END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.ContractType END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.ContractType END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.DepartmentCode END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.DepartmentCode END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.StaffNumber END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.StaffNumber END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 24 THEN B.Firstname END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 24 THEN B.Firstname END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 25 THEN B.Surname END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 25 THEN B.Surname END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 26 THEN B.StaffStatus END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 26 THEN B.StaffStatus END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 27 THEN B.Location END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 27 THEN B.Location END desc
									  ) AS 'RowNumber',  * 
		FROM (
			select *,
			(CONVERT(varchar(50),aa.ContractYear) + ' - ' + (CONVERT(varchar(50),aa.ContractYear + 1))) as ContractPeriod,
			(CASE WHEN @ModuleType = 1 THEN (ISNULL((select TOP 1 (CASE Action WHEN 'P' THEN 'Pending' WHEN 'S' THEN 'Submitted' WHEN 'A' THEN 'Completed' END) from PerformanceMgmtComplete where UserID = aa.ID and Year = aa.ContractYear AND Section = 1 order by CreateDate desc),'ns')) ELSE '' END) as PerformanceContract,
			(CASE WHEN @ModuleType = 1 THEN (ISNULL((select TOP 1 (CASE Action WHEN 'P' THEN 'Pending' WHEN 'S' THEN 'Submitted' WHEN 'A' THEN 'Completed' END) from PerformanceMgmtComplete where UserID = aa.ID and Year = aa.ContractYear AND Section = 2 order by CreateDate desc),'ns')) ELSE '' END) as InterimReview,
			(CASE WHEN @ModuleType = 1 THEN (ISNULL((select TOP 1 (CASE Action WHEN 'P' THEN 'Pending' WHEN 'S' THEN 'Submitted' WHEN 'A' THEN 'Completed' END) from PerformanceMgmtComplete where UserID = aa.ID and Year = aa.ContractYear AND Section = 3 order by CreateDate desc),'ns')) ELSE '' END) as FinalReview,
			(select Top 1 ID from PerformanceMgmtComplete where UserId = aa.ID AND Year = aa.ContractYear AND Section = 3 order by CreateDate desc) as FinalContractID
			 from 
				(select 
				u.UserID as ID,s.Firstname,s.Surname,s.Firstname +' '+ s.Surname as StaffName, s.NickName as FullName,s.StaffNum as StaffNumber,u.DefaultdivisionID,u.StaffID,OC.Value as OccuCat,OL.Value as OccuLevel,s.Ext as DepartmentCode,s.DateEmployed,
				D.Value as Division,s.OccCat as OccuCatId,s.OccLevel as OccuLevelId,s.Departmentid as DivisionId,P.Value as Position,RC.Value as ReportCategory,CT.Value as ContractType,(CASE WHEN s.isActive = 1 THEN 'Active' ELSE 'In Active' END) as StaffStatus,
				ptm.ModuleType,(CASE WHEN ptm.Id is null then CAST(0 as BIT) ELSE CAST(1 as BIT) END) as IsTeam,
				STUFF((SELECT ', ' + (pu.Firstname+' '+ pu.Surname)
				FROM Users pu join PerformanceMgmtTeam ptu on pu.UserID = ptu.ProviderUserID
				where ptu.UserID = u.UserID AND ptu.ModuleType = (CASE WHEN ptu.ModuleType is null AND @ModuleType = 1 THEN ptu.ModuleType ELSE @ModuleType END)
				order by ISNULL(ptu.Position,2147483647)
				FOR XML PATH ('')), 1, 1, '') as Manager,
				(select top 1 Year from PerformanceMgmtComplete where UserId = u.UserID AND Year = (CASE WHEN @Cycle IS NOT NULL AND ISNUMERIC(@Cycle) = 1 THEN (CAST(@Cycle as INT) - 1) ELSE Year END) order by CreateDate desc) as ContractYear,
				L.Value as [Location]
				from Users u
				JOIN Staff s on u.StaffID = s.StaffID
				LEFT JOIN Lookup OL on s.OccLevel = OL.LookupID
				LEFT JOIN Lookup OC on s.OccCat = OC.LookupID
				LEFT JOIN Lookup D on s.Departmentid = D.LookupID
				LEFT JOIN Lookup P on s.position = P.LookupID
				LEFT JOIN Lookup RC on s.ProjectReportCategoryID = RC.LookupID
				LEFT JOIN Lookup CT on s.ContractType = CT.LookupID
				LEFT JOIN Lookup L on s.[location] = L.LookupID
				LEFT JOIN (select * from PerformanceMgmtTeam pt where pt.ProviderUserID = @UserID AND pt.ModuleType = (CASE WHEN pt.ModuleType is null AND @ModuleType = 1 THEN pt.ModuleType ELSE @ModuleType END)) ptm ON u.UserID = ptm.UserID
				where s.isActive = (CASE WHEN @StaffStatus IS NULL THEN 1 ELSE @StaffStatus END) AND (CASE WHEN @IsSelected = 1 THEN ptm.Id else 1 END) is not null
				AND (@ModuleType = 2 OR (@ModuleType != 2 AND s.ContractType is not null))
				AND (@DivisionIds = '0' OR CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0) 
				AND (@StaffName IS NULL OR (S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%' OR S.StaffNum LIKE '%'+ @StaffName +'%' OR S.NickName LIKE '%'+ @StaffName +'%')) 
				AND (@DepartmentCode IS NULL OR S.Ext LIKE '%'+ @DepartmentCode +'%') 
				AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, OC.LookupID) + ',' ,  ',' + @OccuCat  + ',') > 0) 
				AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, OL.LookupID) + ',' ,  ',' + @OccuLevel + ',') > 0)
				AND (@ContractType = '0' OR CharIndex(',' + convert(varchar, s.ContractType) + ',' ,  ',' + @ContractType + ',') > 0)
				AND (@Position = '0' OR CharIndex(',' + convert(varchar, s.position) + ',' ,  ',' + @Position + ',') > 0)
				AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, s.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
			) aa
			where
			(@Cycle IS NULL OR 
			(aa.ContractYear IS NOT NULL AND (CONVERT(varchar(50),aa.ContractYear)) LIKE '%'+ CONVERT(varchar(20),(CAST(@Cycle as INT) - 1)) +'%') OR
			(aa.ContractYear IS NULL AND ISNUMERIC(@Cycle) = 1 AND (CAST(@Cycle as INT) - 1) >= Year(aa.DateEmployed)))
		) B
	) C
	WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start) OR @Length = -1);
END
ELSE
BEGIN
	IF (@IsPerformanceContractAdmin = 1)
	BEGIN
		SELECT * 
			FROM (
			SELECT COUNT (*) OVER () AS ROW_COUNT, ROW_NUMBER() OVER (ORDER BY --A.[StaffName]
											CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.[Division] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.[Division] END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.StaffName END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.StaffName END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.FullName END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.FullName END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.OccuCat END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.OccuCat END desc,										
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.OccuLevel END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.OccuLevel END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.Manager END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.Manager END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.Position END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.Position END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.PerformanceContract END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.PerformanceContract END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.InterimReview END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.InterimReview END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.FinalReview END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.FinalReview END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.ContractPeriod END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.ContractPeriod END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.ReportCategory END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.ReportCategory END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.ContractType END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.ContractType END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.DepartmentCode END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.DepartmentCode END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.StaffNumber END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.StaffNumber END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 24 THEN B.Firstname END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 24 THEN B.Firstname END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 25 THEN B.Surname END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 25 THEN B.Surname END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 26 THEN B.StaffStatus END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 26 THEN B.StaffStatus END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 27 THEN B.Location END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 27 THEN B.Location END desc
										  ) AS 'RowNumber',  * 
			FROM (
			select *,
			(CONVERT(varchar(50),aaa.ContractYear) + ' - ' + (CONVERT(varchar(50),aaa.ContractYear + 1))) as ContractPeriod,
			(CASE WHEN @ModuleType = 1 THEN (ISNULL((select TOP 1 (CASE Action WHEN 'P' THEN 'Pending' WHEN 'S' THEN 'Submitted' WHEN 'A' THEN 'Completed' END) from PerformanceMgmtComplete where UserID = aaa.ID and Year = aaa.ContractYear AND Section = 1 order by CreateDate desc),'ns')) ELSE '' END) as PerformanceContract,
			(CASE WHEN @ModuleType = 1 THEN (ISNULL((select TOP 1 (CASE Action WHEN 'P' THEN 'Pending' WHEN 'S' THEN 'Submitted' WHEN 'A' THEN 'Completed' END) from PerformanceMgmtComplete where UserID = aaa.ID and Year = aaa.ContractYear AND Section = 2 order by CreateDate desc),'ns')) ELSE '' END) as InterimReview,
			(CASE WHEN @ModuleType = 1 THEN (ISNULL((select TOP 1 (CASE Action WHEN 'P' THEN 'Pending' WHEN 'S' THEN 'Submitted' WHEN 'A' THEN 'Completed' END) from PerformanceMgmtComplete where UserID = aaa.ID and Year = aaa.ContractYear AND Section = 3 order by CreateDate desc),'ns')) ELSE '' END) as FinalReview,
			(select Top 1 ID from PerformanceMgmtComplete where UserId = aaa.ID AND Year = aaa.ContractYear AND Section = 3 order by CreateDate desc) as FinalContractID
			 from 
				(select DISTINCT
				u.UserID as ID,s.Firstname,s.Surname,s.Firstname +' '+ s.Surname as StaffName,s.NickName as FullName,s.StaffNum as StaffNumber,u.DefaultdivisionID,u.StaffID,OC.Value as OccuCat,OL.Value as OccuLevel,s.Ext as DepartmentCode,s.DateEmployed,
				D.Value as Division,s.OccCat as OccuCatId,s.OccLevel as OccuLevelId,s.Departmentid as DivisionId,P.Value as Position,RC.Value as ReportCategory,CT.Value as ContractType,(CASE WHEN s.isActive = 1 THEN 'Active' ELSE 'In Active' END) as StaffStatus,
				ptm.ModuleType,(CASE WHEN ptm.Id is null then  CAST(0 as BIT) ELSE CAST(1 as BIT) END) as IsTeam,
				STUFF((SELECT ', ' + (pu.Firstname+' '+ pu.Surname)
				FROM Users pu join PerformanceMgmtTeam ptu on pu.UserID = ptu.ProviderUserID
				where ptu.UserID = u.UserID AND ptu.ModuleType = (CASE WHEN ptu.ModuleType is null AND @ModuleType = 1 THEN ptu.ModuleType ELSE @ModuleType END)
				order by ISNULL(ptu.Position,2147483647)
				FOR XML PATH ('')), 1, 1, '') as Manager,
				(select top 1 Year from PerformanceMgmtComplete where UserId = u.UserID AND Year = (CASE WHEN @Cycle IS NOT NULL AND ISNUMERIC(@Cycle) = 1 THEN (CAST(@Cycle as INT) - 1) ELSE Year END) order by CreateDate desc) as ContractYear,
				L.Value as [Location]
				from UserDivisions ud
				JOIN UserDivisions udd on ud.DivisionID = udd.DivisionID
				JOIN Users u ON udd.UserID = u.UserID
				JOIN Staff s on u.StaffID = s.StaffID
				LEFT JOIN Lookup OL on s.OccLevel = OL.LookupID
				LEFT JOIN Lookup OC on s.OccCat = OC.LookupID
				LEFT JOIN Lookup D on s.Departmentid = D.LookupID
				LEFT JOIN Lookup P on s.position = P.LookupID
				LEFT JOIN Lookup RC on s.ProjectReportCategoryID = RC.LookupID
				LEFT JOIN Lookup CT on s.ContractType = CT.LookupID
				LEFT JOIN Lookup L on s.[location] = L.LookupID
				LEFT JOIN (select * from PerformanceMgmtTeam pt where pt.ProviderUserID = @UserID AND pt.ModuleType = (CASE WHEN pt.ModuleType is null AND @ModuleType = 1 THEN pt.ModuleType ELSE @ModuleType END)) ptm 
				ON u.UserID = ptm.UserID
				LEFT JOIN (select top 1 * from PerformanceMgmtComplete order by CreateDate desc) pm on u.UserID = pm.UserId
				where s.isActive = (CASE WHEN @StaffStatus IS NULL THEN 1 ELSE @StaffStatus END) AND ud.UserID = @LoggedInUser AND (CASE WHEN @IsSelected = 1 THEN ptm.Id else 1 END) is not null
				AND (@ModuleType = 2 OR (@ModuleType != 2 AND s.ContractType is not null))
				AND (@DivisionIds = '0' OR CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0) 
				AND (@StaffName IS NULL OR (S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%' OR S.StaffNum LIKE '%'+ @StaffName +'%' OR S.NickName LIKE '%'+ @StaffName +'%')) 
				AND (@DepartmentCode IS NULL OR S.Ext LIKE '%'+ @DepartmentCode +'%') 
				AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, OC.LookupID) + ',' ,  ',' + @OccuCat  + ',') > 0) 
				AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, OL.LookupID) + ',' ,  ',' + @OccuLevel + ',') > 0)
				AND (@ContractType = '0' OR CharIndex(',' + convert(varchar, s.ContractType) + ',' ,  ',' + @ContractType + ',') > 0)
				AND (@Position = '0' OR CharIndex(',' + convert(varchar, s.position) + ',' ,  ',' + @Position + ',') > 0)
				AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, s.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
				) aaa
				where
			(@Cycle IS NULL OR 
			(aaa.ContractYear IS NOT NULL AND (CONVERT(varchar(50),aaa.ContractYear)) LIKE '%'+ CONVERT(varchar(20),(CAST(@Cycle as INT) - 1)) +'%') OR
			(aaa.ContractYear IS NULL AND ISNUMERIC(@Cycle) = 1 AND (CAST(@Cycle as INT) - 1) >= Year(aaa.DateEmployed)))
			) B
		) C
		WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start) OR @Length = -1);
	END
	ELSE
	BEGIN
		SELECT  * 
			FROM (
			SELECT COUNT (*) OVER () AS ROW_COUNT, ROW_NUMBER() OVER (ORDER BY --A.[StaffName]
											CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.[Division] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.[Division] END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.StaffName END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.StaffName END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.FullName END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.FullName END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.OccuCat END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.OccuCat END desc,										
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.OccuLevel END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.OccuLevel END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.Manager END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.Manager END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.Position END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.Position END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.PerformanceContract END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.PerformanceContract END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.InterimReview END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.InterimReview END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.FinalReview END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.FinalReview END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.ContractPeriod END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.ContractPeriod END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.ReportCategory END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.ReportCategory END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.ContractType END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.ContractType END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.DepartmentCode END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.DepartmentCode END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.StaffNumber END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.StaffNumber END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 24 THEN B.Firstname END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 24 THEN B.Firstname END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 25 THEN B.Surname END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 25 THEN B.Surname END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 26 THEN B.StaffStatus END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 26 THEN B.StaffStatus END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 27 THEN B.Location END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 27 THEN B.Location END desc
										  ) AS 'RowNumber',  * 
			FROM (
			select *,
			(CONVERT(varchar(50),aaa.ContractYear) + ' - ' + (CONVERT(varchar(50),aaa.ContractYear + 1))) as ContractPeriod,
			(CASE WHEN @ModuleType = 1 THEN (ISNULL((select TOP 1 (CASE Action WHEN 'P' THEN 'Pending' WHEN 'S' THEN 'Submitted' WHEN 'A' THEN 'Completed' END) from PerformanceMgmtComplete where UserID = aaa.ID and Year = aaa.ContractYear AND Section = 1 order by CreateDate desc),'ns')) ELSE '' END) as PerformanceContract,
			(CASE WHEN @ModuleType = 1 THEN (ISNULL((select TOP 1 (CASE Action WHEN 'P' THEN 'Pending' WHEN 'S' THEN 'Submitted' WHEN 'A' THEN 'Completed' END) from PerformanceMgmtComplete where UserID = aaa.ID and Year = aaa.ContractYear AND Section = 2 order by CreateDate desc),'ns')) ELSE '' END) as InterimReview,
			(CASE WHEN @ModuleType = 1 THEN (ISNULL((select TOP 1 (CASE Action WHEN 'P' THEN 'Pending' WHEN 'S' THEN 'Submitted' WHEN 'A' THEN 'Completed' END) from PerformanceMgmtComplete where UserID = aaa.ID and Year = aaa.ContractYear AND Section = 3 order by CreateDate desc),'ns')) ELSE '' END) as FinalReview,
			(select Top 1 ID from PerformanceMgmtComplete where UserId = aaa.ID AND Year = aaa.ContractYear AND Section = 3 order by CreateDate desc) as FinalContractID
			 from 
				(select 
				u.UserID as ID,s.Firstname,s.Surname,s.Firstname +' '+ s.Surname as StaffName,s.NickName as FullName,s.StaffNum as StaffNumber,u.DefaultdivisionID,u.StaffID,OC.Value as OccuCat,OL.Value as OccuLevel,s.Ext as DepartmentCode,s.DateEmployed,
				D.Value as Division,s.OccCat as OccuCatId,s.OccLevel as OccuLevelId,s.Departmentid as DivisionId,P.Value as Position,RC.Value as ReportCategory,CT.Value as ContractType,(CASE WHEN s.isActive = 1 THEN 'Active' ELSE 'In Active' END) as StaffStatus,
				ptm.ModuleType,(CASE WHEN ptm.Id is null then CAST(0 as BIT) ELSE CAST(1 as BIT) END) as IsTeam,
				STUFF((SELECT ', ' + (pu.Firstname+' '+ pu.Surname)
				FROM Users pu join PerformanceMgmtTeam ptu on pu.UserID = ptu.ProviderUserID
				where ptu.UserID = u.UserID AND ptu.ModuleType = (CASE WHEN ptu.ModuleType is null AND @ModuleType = 1 THEN ptu.ModuleType ELSE @ModuleType END)
				order by ISNULL(ptu.Position,2147483647)
				FOR XML PATH ('')), 1, 1, '') as Manager,
				(select top 1 Year from PerformanceMgmtComplete where UserId = u.UserID AND Year = (CASE WHEN @Cycle IS NOT NULL AND ISNUMERIC(@Cycle) = 1 THEN (CAST(@Cycle as INT) - 1) ELSE Year END) order by CreateDate desc) as ContractYear,
				L.Value as [Location]
				from Users u
				JOIN Staff s on u.StaffID = s.StaffID
				LEFT JOIN Lookup OL on s.OccLevel = OL.LookupID
				LEFT JOIN Lookup OC on s.OccCat = OC.LookupID
				LEFT JOIN Lookup D on s.Departmentid = D.LookupID
				LEFT JOIN Lookup P on s.position = P.LookupID
				LEFT JOIN Lookup RC on s.ProjectReportCategoryID = RC.LookupID
				LEFT JOIN Lookup CT on s.ContractType = CT.LookupID
				LEFT JOIN Lookup L on s.[location] = L.LookupID
				LEFT JOIN (select * from PerformanceMgmtTeam pt where pt.ProviderUserID = @LoggedInUser AND pt.ModuleType = (CASE WHEN pt.ModuleType is null AND @ModuleType = 1 THEN pt.ModuleType ELSE @ModuleType END)) ptm 
				ON u.UserID = ptm.UserID
				LEFT JOIN (select top 1 * from PerformanceMgmtComplete order by CreateDate desc) pm on u.UserID = pm.UserId
				where s.isActive = (CASE WHEN @StaffStatus IS NULL THEN 1 ELSE @StaffStatus END) 
				AND ((ISNULL(@IsPerformanceContractManager,0) = 1 AND (ptm.ProviderUserID = @LoggedInUser OR u.UserID = @LoggedInUser)) OR (ISNULL(@IsPerformanceContractManager,0) = 0 AND u.UserID = @LoggedInUser)) 
				AND ((ISNULL(@IsPerformanceContractManager,0) = 1 AND (CASE WHEN @IsSelected = 1 THEN ptm.Id else 1 END) is not null) OR (ISNULL(@IsPerformanceContractManager,0) = 0))
				AND (@ModuleType = 2 OR (@ModuleType != 2 AND s.ContractType is not null))
				AND (@DivisionIds = '0' OR CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0) 
				AND (@StaffName IS NULL OR (S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%' OR S.StaffNum LIKE '%'+ @StaffName +'%' OR S.NickName LIKE '%'+ @StaffName +'%')) 
				AND (@DepartmentCode IS NULL OR S.Ext LIKE '%'+ @DepartmentCode +'%') 
				AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, OC.LookupID) + ',' ,  ',' + @OccuCat  + ',') > 0) 
				AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, OL.LookupID) + ',' ,  ',' + @OccuLevel + ',') > 0)
				AND (@ContractType = '0' OR CharIndex(',' + convert(varchar, s.ContractType) + ',' ,  ',' + @ContractType + ',') > 0)
				AND (@Position = '0' OR CharIndex(',' + convert(varchar, s.position) + ',' ,  ',' + @Position + ',') > 0)
				AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, s.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
				) aaa
				where
			(@Cycle IS NULL OR 
			(aaa.ContractYear IS NOT NULL AND (CONVERT(varchar(50),aaa.ContractYear)) LIKE '%'+ CONVERT(varchar(20),(CAST(@Cycle as INT) - 1)) +'%') OR
			(aaa.ContractYear IS NULL AND ISNUMERIC(@Cycle) = 1 AND (CAST(@Cycle as INT) - 1) >= Year(aaa.DateEmployed)))
			) B
		) C
		WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start) OR @Length = -1);
	END
END
END
GO