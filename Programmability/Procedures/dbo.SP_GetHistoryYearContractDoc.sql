SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetHistoryYearContractDoc]
(
	@Start AS INT,
	@Length AS INT,
	@SortColumn AS INT,
	@SortDir AS NVARCHAR(10),
	@DivisionIds AS NVARCHAR(MAX),
	@StaffName AS NVARCHAR(MAX),
	@OccuCat AS NVARCHAR(MAX),
	@OccuLevel AS NVARCHAR(MAX),
	@Position AS NVARCHAR(MAX),
	@ContractType AS NVARCHAR(MAX),
	@ReportCategory AS NVARCHAR(MAX),
	@UserID AS INT,
	@IsAdmin AS BIT,
	@IsPerformanceContractAdmin AS BIT,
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
Last modified     :     2024-08-28
Comments          :     added finalized by in the list

***************************************************************************/

BEGIN

IF (@IsAdmin = 1)
BEGIN
	SELECT * 
	FROM (
		SELECT COUNT (*) OVER () AS ROW_COUNT, ROW_NUMBER() OVER (ORDER BY --A.[StaffName]
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.DisplayYear END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.DisplayYear END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.StaffNumber END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.StaffNumber END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.Firstname END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.Firstname END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.Surname END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.Surname END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.StaffName END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.StaffName END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.FullName END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.FullName END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.Division END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.Division END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.Position END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.Position END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.ReportCategory END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.ReportCategory END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.ContractType END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.ContractType END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.DepartmentCode END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.DepartmentCode END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.StaffStatus END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.StaffStatus END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.Manager END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.Manager END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.OccLevel END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.OccLevel END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.OccCat END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.OccCat END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.Contract END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.Contract END desc,										
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 17 THEN B.Interim END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 17 THEN B.Interim END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 18 THEN B.Finally END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 18 THEN B.Finally END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 32 THEN B.FinalizedBy END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 32 THEN B.FinalizedBy END desc
									  ) AS 'RowNumber',  * 
		FROM (
			select AA.*,
			OL.Value as OccLevel, OC.Value as OccCat,CT.Value as ContractType,fnl.fnlsedBy as FinalizedBy
			from
			(select *,
			ISNULL(ISNULL((select TOP 1 OccCat from StaffContractLog scl where A.STaffID = scl.STaffID AND A.FirstContractDate > scl.DateChanged order by scl.DateChanged desc),
			(select TOP 1 OccCat from StaffContractLog scl where A.STaffID = scl.STaffID AND A.FirstContractDate < scl.DateChanged order by scl.DateChanged)),
			(select OccCat from Staff where StaffID = A.StaffID))as OccCatID,
			ISNULL(ISNULL((select TOP 1 OccLevel from StaffContractLog scl where A.STaffID = scl.STaffID AND A.FirstContractDate > scl.DateChanged order by scl.DateChanged desc),
			(select TOP 1 OccLevel from StaffContractLog scl where A.STaffID = scl.STaffID AND A.FirstContractDate < scl.DateChanged order by scl.DateChanged)),
			(select OccLevel from Staff where StaffID = A.StaffID)) as OccLevelID
			from 
			(select u.UserID,s.Firstname + ' '+s.Surname as StaffName,s.Firstname,s.Surname,s.StaffNum as StaffNumber,s.NickName as FullName,pc.Year,RC.Value as ReportCategory,D.Value as Division,
			s.StaffID,RC.LookupID as ReportCategoryID,s.Ext as DepartmentCode,P.Value as Position,(CASE WHEN s.isActive = 1 THEN 'Active' ELSE 'In Active' END) as StaffStatus,
			(CONVERT(varchar(50),pc.Year) + ' - ' + (CONVERT(varchar(50),pc.Year + 1))) as DisplayYear,
			ISNULL((select TOP 1 (CASE 
			WHEN Action = 'A' THEN 'Completed'
			WHEN Action = 'S' THEN 'Submitted'
			ELSE 'Pending' END) + '~' +  ISNULL(convert(varchar,(select top 1 Date from PerformanceContractStatus_Log where ContractID = pmcc.ID order by Date desc), 0),'') + '~' + Convert(varchar,ISNULL(pmcc.ContractType,0))
			 + '~' + Convert(varchar,pmcc.CreateDate,0)
			from PerformanceMgmtComplete pmcc 
			 where Year = pc.Year and pmcc.UserId = pc.UserId and pmcc.Section = 1 and ISNULL(pmcc.ContractType,0) = ISNULL(pc.ContractType,0) order by pmcc.CreateDate desc),'Pending') as Contract,
			ISNULL((select TOP 1 (CASE 
			WHEN Action = 'A' THEN 'Completed'
			WHEN Action = 'S' THEN 'Submitted'
			ELSE 'Pending' END) + '~' +  ISNULL(convert(varchar,(select top 1 Date from PerformanceContractStatus_Log where ContractID = pmci.ID order by Date desc), 0),'') + '~' + Convert(varchar,ISNULL(pmci.ContractType,0))
			 + '~' + Convert(varchar,pmci.CreateDate,0)
			from PerformanceMgmtComplete pmci
			 where Year = pc.Year and pmci.UserId = pc.UserId and pmci.Section = 2 and ISNULL(pmci.ContractType,0) = ISNULL(pc.ContractType,0) order by pmci.CreateDate desc),'Pending') as Interim,
			ISNULL((select TOP 1 (CASE 
			WHEN Action = 'A' THEN 'Completed'
			WHEN Action = 'S' THEN 'Submitted'
			ELSE 'Pending' END) + '~' +  ISNULL(convert(varchar,(select top 1 Date from PerformanceContractStatus_Log where ContractID = pmcf.ID order by Date desc), 0),'') + '~' + Convert(varchar,ISNULL(pmcf.ContractType,0))
			 + '~' + Convert(varchar,pmcf.CreateDate,0)
			from PerformanceMgmtComplete pmcf
			 where Year = pc.Year and pmcf.UserId = pc.UserId and pmcf.Section = 3 and ISNULL(pmcf.ContractType,0) = ISNULL(pc.ContractType,0) order by pmcf.CreateDate desc),'Pending') as Finally,
			STUFF((SELECT ', ' + (pu.Firstname+' '+ pu.Surname) FROM Users pu join PerformanceMgmtTeam ptu on pu.UserID = ptu.ProviderUserID
			where ptu.UserID = u.UserID AND ptu.ModuleType = (CASE WHEN ptu.ModuleType is null AND @ModuleType = 1 THEN ptu.ModuleType ELSE @ModuleType END)
			order by ISNULL(ptu.Position,2147483647)
			FOR XML PATH ('')), 1, 1, '') as Manager,
			(select Top 1 ID from PerformanceMgmtComplete where UserId = pc.UserId AND Year = pc.Year AND Section = 3 order by CreateDate desc) as FinalContractID,
			(select Top 1 CreateDate from PerformanceMgmtComplete where UserId = pc.UserId AND Year = pc.Year AND Section = 1 order by CreateDate desc) as FirstContractDate,
			pc.ContractType as ContractTypeID
			from PerformanceMgmtComplete pc 
			JOIN Users u on pc.UserId = u.UserID
			JOIN Staff s on u.StaffID = s.StaffID
			LEFT JOIN Lookup D on s.Departmentid = D.LookupID
			LEFT JOIN Lookup P on s.position = P.LookupID
			LEFT JOIN Lookup RC on s.ProjectReportCategoryID = RC.LookupID
			where s.isActive = (CASE WHEN @StaffStatus IS NULL THEN 1 ELSE @StaffStatus END) AND pc.UserId = (CASE WHEN @UserID is not null THEN @UserID ELSE pc.UserId END)
			AND s.ContractType is not null
			AND (@DivisionIds = '0' OR CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0) 
			AND (@StaffName IS NULL OR (S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%' OR S.StaffNum LIKE '%'+ @StaffName +'%')) 
			AND (@DepartmentCode IS NULL OR S.Ext LIKE '%'+ @DepartmentCode +'%') 
			AND (@Cycle IS NULL OR (CONVERT(varchar(50),pc.Year) + '-' + (CONVERT(varchar(50),pc.Year + 1))) LIKE '%'+ @Cycle +'%')
			AND (@Position = '0' OR CharIndex(',' + convert(varchar, P.LookupID) + ',' ,  ',' + @Position + ',') > 0)
			AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
			group by pc.ContractType, pc.Year, pc.UserId,u.UserID,s.Firstname,s.Surname,s.StaffNum,s.NickName,s.isActive,s.StaffID,RC.LookupID,s.Ext,D.Value,RC.Value,P.Value)
			as A 
			where A.Contract LIKE '%complete%' AND A.Interim LIKE '%complete%' AND A.Finally LIKE '%complete%')AA
			LEFT JOIN Lookup OL on AA.OccLevelID = OL.LookupID
			LEFT JOIN Lookup OC on AA.OccCatID = OC.LookupID
			LEFT JOIN Lookup CT on AA.ContractTypeID = CT.LookupID
			left join (select ID,TempID as FinalizedByID from PerformanceMgmtComplete) pmc on AA.FinalContractID = pmc.ID
			left join (select UserID as usrID,ISNULL(FirstName,'') + ISNULL(' ' + Surname,'') as fnlsedBy from Users) fnl on pmc.FinalizedByID = fnl.usrID
			where 
			(@OccuCat = '0' OR CharIndex(',' + convert(varchar, OC.LookupID) + ',' ,  ',' + @OccuCat  + ',') > 0) 
			AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, OL.LookupID) + ',' ,  ',' + @OccuLevel + ',') > 0)
			AND (@ContractType = '0' OR CharIndex(',' + convert(varchar,CT.LookupID) + ',' ,  ',' + @ContractType + ',') > 0)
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
											CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.DisplayYear END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.DisplayYear END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.StaffNumber END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.StaffNumber END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.Firstname END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.Firstname END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.Surname END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.Surname END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.StaffName END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.StaffName END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.FullName END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.FullName END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.Division END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.Division END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.Position END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.Position END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.ReportCategory END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.ReportCategory END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.ContractType END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.ContractType END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.DepartmentCode END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.DepartmentCode END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.StaffStatus END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.StaffStatus END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.Manager END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.Manager END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.OccLevel END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.OccLevel END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.OccCat END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.OccCat END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.Contract END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.Contract END desc,										
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 17 THEN B.Interim END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 17 THEN B.Interim END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 18 THEN B.Finally END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 18 THEN B.Finally END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 32 THEN B.FinalizedBy END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 32 THEN B.FinalizedBy END desc
										  ) AS 'RowNumber',  * 
			FROM (
				select AA.*,
				OL.Value as OccLevel, OC.Value as OccCat,CT.Value as ContractType,fnl.fnlsedBy as FinalizedBy
				from
				(select *,
				ISNULL(ISNULL((select TOP 1 OccCat from StaffContractLog scl where A.STaffID = scl.STaffID AND A.FirstContractDate > scl.DateChanged order by scl.DateChanged desc),
				(select TOP 1 OccCat from StaffContractLog scl where A.STaffID = scl.STaffID AND A.FirstContractDate < scl.DateChanged order by scl.DateChanged)),
				(select OccCat from Staff where StaffID = A.StaffID))as OccCatID,
				ISNULL(ISNULL((select TOP 1 OccLevel from StaffContractLog scl where A.STaffID = scl.STaffID AND A.FirstContractDate > scl.DateChanged order by scl.DateChanged desc),
				(select TOP 1 OccLevel from StaffContractLog scl where A.STaffID = scl.STaffID AND A.FirstContractDate < scl.DateChanged order by scl.DateChanged)),
				(select OccLevel from Staff where StaffID = A.StaffID)) as OccLevelID
				from
				(select u.UserID,s.Firstname + ' '+s.Surname as StaffName,s.Firstname,s.Surname,s.StaffNum as StaffNumber,s.NickName as FullName,pc.Year,RC.Value as ReportCategory,D.Value as Division,
				s.StaffID,RC.LookupID as ReportCategoryID,s.Ext as DepartmentCode,P.Value as Position,(CASE WHEN s.isActive = 1 THEN 'Active' ELSE 'In Active' END) as StaffStatus,
				(CONVERT(varchar(50),pc.Year) + ' - ' + (CONVERT(varchar(50),pc.Year + 1))) as DisplayYear,
				ISNULL((select TOP 1 (CASE 
				WHEN Action = 'A' THEN 'Completed'
				WHEN Action = 'S' THEN 'Submitted'
				ELSE 'Pending' END) + '~' +  ISNULL(convert(varchar,(select top 1 Date from PerformanceContractStatus_Log where ContractID = pmcc.ID order by Date desc), 0),'') + '~' + Convert(varchar,ISNULL(pmcc.ContractType,0))
				 + '~' + Convert(varchar,pmcc.CreateDate,0)
				from PerformanceMgmtComplete pmcc 
				 where Year = pc.Year and pmcc.UserId = pc.UserId and pmcc.Section = 1 and ISNULL(pmcc.ContractType,0) = ISNULL(pc.ContractType,0) order by pmcc.CreateDate desc),'Pending') as Contract,
				ISNULL((select TOP 1 (CASE 
				WHEN Action = 'A' THEN 'Completed'
				WHEN Action = 'S' THEN 'Submitted'
				ELSE 'Pending' END) + '~' +  ISNULL(convert(varchar,(select top 1 Date from PerformanceContractStatus_Log where ContractID = pmci.ID order by Date desc), 0),'') + '~' + Convert(varchar,ISNULL(pmci.ContractType,0))
				 + '~' + Convert(varchar,pmci.CreateDate,0)
				from PerformanceMgmtComplete pmci
				 where Year = pc.Year and pmci.UserId = pc.UserId and pmci.Section = 2 and ISNULL(pmci.ContractType,0) = ISNULL(pc.ContractType,0) order by pmci.CreateDate desc),'Pending') as Interim,
				ISNULL((select TOP 1 (CASE 
				WHEN Action = 'A' THEN 'Completed'
				WHEN Action = 'S' THEN 'Submitted'
				ELSE 'Pending' END) + '~' +  ISNULL(convert(varchar,(select top 1 Date from PerformanceContractStatus_Log where ContractID = pmcf.ID order by Date desc), 0),'') + '~' + Convert(varchar,ISNULL(pmcf.ContractType,0))
				 + '~' + Convert(varchar,pmcf.CreateDate,0)
				from PerformanceMgmtComplete pmcf
				 where Year = pc.Year and pmcf.UserId = pc.UserId and pmcf.Section = 3 and ISNULL(pmcf.ContractType,0) = ISNULL(pc.ContractType,0) order by pmcf.CreateDate desc),'Pending') as Finally,
				STUFF((SELECT ', ' + (pu.Firstname+' '+ pu.Surname) FROM Users pu join PerformanceMgmtTeam ptu on pu.UserID = ptu.ProviderUserID
				where ptu.UserID = u.UserID AND ptu.ModuleType = (CASE WHEN ptu.ModuleType is null AND @ModuleType = 1 THEN ptu.ModuleType ELSE @ModuleType END)
				order by ISNULL(ptu.Position,2147483647)
				FOR XML PATH ('')), 1, 1, '') as Manager,
				(select Top 1 ID from PerformanceMgmtComplete where UserId = pc.UserId AND Year = pc.Year AND Section = 3 order by CreateDate desc) as FinalContractID,
				(select Top 1 CreateDate from PerformanceMgmtComplete where UserId = pc.UserId AND Year = pc.Year AND Section = 1 order by CreateDate desc) as FirstContractDate,
				pc.ContractType as ContractTypeID
				from UserDivisions ud 
				JOIN UserDivisions udd on udd.DivisionID = ud.DivisionID
				JOIN Users u on u.UserID = udd.UserID
				JOIN Staff s on u.StaffID = s.StaffID
				JOIN PerformanceMgmtComplete pc on pc.UserId = u.UserID
				LEFT JOIN Lookup D on s.Departmentid = D.LookupID
				LEFT JOIN Lookup P on s.position = P.LookupID
				LEFT JOIN Lookup RC on s.ProjectReportCategoryID = RC.LookupID
				where s.isActive = (CASE WHEN @StaffStatus IS NULL THEN 1 ELSE @StaffStatus END) and ud.UserID = @LoggedInUser AND pc.UserId = (CASE WHEN @UserID is not null THEN @UserID ELSE pc.UserId END)
				AND s.ContractType is not null
				AND (@DivisionIds = '0' OR CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0) 
				AND (@StaffName IS NULL OR (S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%' OR S.StaffNum LIKE '%'+ @StaffName +'%')) 
				AND (@DepartmentCode IS NULL OR S.Ext LIKE '%'+ @DepartmentCode +'%') 
				AND (@Cycle IS NULL OR (CONVERT(varchar(50),pc.Year) + '-' + (CONVERT(varchar(50),pc.Year + 1))) LIKE '%'+ @Cycle +'%')
				AND (@Position = '0' OR CharIndex(',' + convert(varchar, P.LookupID) + ',' ,  ',' + @Position + ',') > 0)
				AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
				group by pc.ContractType,  pc.Year, pc.UserId,u.UserID,s.Firstname,s.Surname,s.StaffNum,s.NickName,s.isActive,s.StaffID,RC.LookupID,s.Ext,D.Value,RC.Value,P.Value)
				as A 
				where A.Contract LIKE '%complete%' AND A.Interim LIKE '%complete%' AND A.Finally LIKE '%complete%')AA
				LEFT JOIN Lookup OL on AA.OccLevelID = OL.LookupID
				LEFT JOIN Lookup OC on AA.OccCatID = OC.LookupID
				LEFT JOIN Lookup CT on AA.ContractTypeID = CT.LookupID
				left join (select ID,TempID as FinalizedByID from PerformanceMgmtComplete) pmc on AA.FinalContractID = pmc.ID
				left join (select UserID as usrID,ISNULL(FirstName,'') + ISNULL(' ' + Surname,'') as fnlsedBy from Users) fnl on pmc.FinalizedByID = fnl.usrID
				where 
				(@OccuCat = '0' OR CharIndex(',' + convert(varchar, OC.LookupID) + ',' ,  ',' + @OccuCat  + ',') > 0) 
				AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, OL.LookupID) + ',' ,  ',' + @OccuLevel + ',') > 0)
				AND (@ContractType = '0' OR CharIndex(',' + convert(varchar,CT.LookupID) + ',' ,  ',' + @ContractType + ',') > 0)
			) B
		) C
		WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start) OR @Length = -1);
	END
	ELSE
	BEGIN
		SELECT  * 
			FROM (
			SELECT COUNT (*) OVER () AS ROW_COUNT, ROW_NUMBER() OVER (ORDER BY --A.[StaffName]
											CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.DisplayYear END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.DisplayYear END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.StaffNumber END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.StaffNumber END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.Firstname END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.Firstname END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.Surname END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.Surname END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.StaffName END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.StaffName END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.FullName END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.FullName END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.Division END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.Division END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.Position END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.Position END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.ReportCategory END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.ReportCategory END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.ContractType END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.ContractType END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.DepartmentCode END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.DepartmentCode END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.StaffStatus END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.StaffStatus END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.Manager END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.Manager END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.OccLevel END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.OccLevel END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.OccCat END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.OccCat END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.Contract END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.Contract END desc,										
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 17 THEN B.Interim END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 17 THEN B.Interim END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 18 THEN B.Finally END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 18 THEN B.Finally END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 32 THEN B.FinalizedBy END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 32 THEN B.FinalizedBy END desc
										  ) AS 'RowNumber',  * 
			FROM (
				select AA.*,
				OL.Value as OccLevel, OC.Value as OccCat,CT.Value as ContractType,fnl.fnlsedBy as FinalizedBy
				from
				(select *,
				ISNULL(ISNULL((select TOP 1 OccCat from StaffContractLog scl where A.STaffID = scl.STaffID AND A.FirstContractDate > scl.DateChanged order by scl.DateChanged desc),
				(select TOP 1 OccCat from StaffContractLog scl where A.STaffID = scl.STaffID AND A.FirstContractDate < scl.DateChanged order by scl.DateChanged)),
				(select OccCat from Staff where StaffID = A.StaffID))as OccCatID,
				ISNULL(ISNULL((select TOP 1 OccLevel from StaffContractLog scl where A.STaffID = scl.STaffID AND A.FirstContractDate > scl.DateChanged order by scl.DateChanged desc),
				(select TOP 1 OccLevel from StaffContractLog scl where A.STaffID = scl.STaffID AND A.FirstContractDate < scl.DateChanged order by scl.DateChanged)),
				(select OccLevel from Staff where StaffID = A.StaffID)) as OccLevelID
				from
				(select u.UserID,s.Firstname + ' '+s.Surname as StaffName,s.Firstname,s.Surname,s.StaffNum as StaffNumber,s.NickName as FullName,pc.Year,RC.Value as ReportCategory,D.Value as Division,
				s.StaffID,RC.LookupID as ReportCategoryID,s.Ext as DepartmentCode,P.Value as Position,(CASE WHEN s.isActive = 1 THEN 'Active' ELSE 'In Active' END) as StaffStatus,
				(CONVERT(varchar(50),pc.Year) + ' - ' + (CONVERT(varchar(50),pc.Year + 1))) as DisplayYear,
				ISNULL((select TOP 1 (CASE 
				WHEN Action = 'A' THEN 'Completed'
				WHEN Action = 'S' THEN 'Submitted'
				ELSE 'Pending' END) + '~' +  ISNULL(convert(varchar,(select top 1 Date from PerformanceContractStatus_Log where ContractID = pmcc.ID order by Date desc), 0),'') + '~' + Convert(varchar,ISNULL(pmcc.ContractType,0))
				 + '~' + Convert(varchar,pmcc.CreateDate,0)
				from PerformanceMgmtComplete pmcc 
				 where Year = pc.Year and pmcc.UserId = pc.UserId and pmcc.Section = 1 and ISNULL(pmcc.ContractType,0) = ISNULL(pc.ContractType,0) order by pmcc.CreateDate desc),'Pending') as Contract,
				ISNULL((select TOP 1 (CASE 
				WHEN Action = 'A' THEN 'Completed'
				WHEN Action = 'S' THEN 'Submitted'
				ELSE 'Pending' END) + '~' +  ISNULL(convert(varchar,(select top 1 Date from PerformanceContractStatus_Log where ContractID = pmci.ID order by Date desc), 0),'') + '~' + Convert(varchar,ISNULL(pmci.ContractType,0))
				 + '~' + Convert(varchar,pmci.CreateDate,0)
				from PerformanceMgmtComplete pmci
				 where Year = pc.Year and pmci.UserId = pc.UserId and pmci.Section = 2 and ISNULL(pmci.ContractType,0) = ISNULL(pc.ContractType,0) order by pmci.CreateDate desc),'Pending') as Interim,
				ISNULL((select TOP 1 (CASE 
				WHEN Action = 'A' THEN 'Completed'
				WHEN Action = 'S' THEN 'Submitted'
				ELSE 'Pending' END) + '~' +  ISNULL(convert(varchar,(select top 1 Date from PerformanceContractStatus_Log where ContractID = pmcf.ID order by Date desc), 0),'') + '~' + Convert(varchar,ISNULL(pmcf.ContractType,0))
				 + '~' + Convert(varchar,pmcf.CreateDate,0)
				from PerformanceMgmtComplete pmcf
				 where Year = pc.Year and pmcf.UserId = pc.UserId and pmcf.Section = 3 and ISNULL(pmcf.ContractType,0) = ISNULL(pc.ContractType,0) order by pmcf.CreateDate desc),'Pending') as Finally,
				STUFF((SELECT ', ' + (pu.Firstname+' '+ pu.Surname) FROM Users pu join PerformanceMgmtTeam ptu on pu.UserID = ptu.ProviderUserID
				where ptu.UserID = u.UserID AND ptu.ModuleType = (CASE WHEN ptu.ModuleType is null AND @ModuleType = 1 THEN ptu.ModuleType ELSE @ModuleType END)
				order by ISNULL(ptu.Position,2147483647)
				FOR XML PATH ('')), 1, 1, '') as Manager,
				(select Top 1 ID from PerformanceMgmtComplete where UserId = pc.UserId AND Year = pc.Year AND Section = 3 order by CreateDate desc) as FinalContractID,
				(select Top 1 CreateDate from PerformanceMgmtComplete where UserId = pc.UserId AND Year = pc.Year AND Section = 1 order by CreateDate desc) as FirstContractDate,
				pc.ContractType as ContractTypeID
				from PerformanceMgmtComplete pc 
				JOIN Users u on pc.UserId = u.UserID
				LEFT JOIN (select * from PerformanceMgmtTeam pt where pt.ModuleType = (CASE WHEN pt.ModuleType is null AND @ModuleType = 1 THEN pt.ModuleType ELSE @ModuleType END)) pmt on u.UserID = pmt.UserID
				JOIN Staff s on u.StaffID = s.StaffID
				LEFT JOIN Lookup D on s.Departmentid = D.LookupID
				LEFT JOIN Lookup P on s.position = P.LookupID
				LEFT JOIN Lookup RC on s.ProjectReportCategoryID = RC.LookupID
				where s.isActive = (CASE WHEN @StaffStatus IS NULL THEN 1 ELSE @StaffStatus END) 
				AND ((ISNULL(@IsPerformanceContractManager,0) = 1 AND (pmt.ProviderUserID = @LoggedInUser OR u.UserID = @LoggedInUser)) OR (ISNULL(@IsPerformanceContractManager,0) = 0 AND u.UserID = @LoggedInUser)) 
				AND pc.UserId = (CASE WHEN @UserID is not null THEN @UserID ELSE pc.UserId END)
				AND s.ContractType is not null
				AND (@DivisionIds = '0' OR CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0) 
				AND (@StaffName IS NULL OR (S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%' OR S.StaffNum LIKE '%'+ @StaffName +'%')) 
				AND (@DepartmentCode IS NULL OR S.Ext LIKE '%'+ @DepartmentCode +'%') 
				AND (@Cycle IS NULL OR (CONVERT(varchar(50),pc.Year) + '-' + (CONVERT(varchar(50),pc.Year + 1))) LIKE '%'+ @Cycle +'%')
				AND (@Position = '0' OR CharIndex(',' + convert(varchar, P.LookupID) + ',' ,  ',' + @Position + ',') > 0)
				AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
				group by pc.ContractType,  pc.Year, pc.UserId,u.UserID,s.Firstname,s.Surname,s.StaffNum,s.NickName,s.isActive,s.StaffID,RC.LookupID,s.Ext,D.Value,RC.Value,P.Value)
				as A where A.Contract LIKE '%complete%' AND A.Interim LIKE '%complete%' AND A.Finally LIKE '%complete%')AA
				LEFT JOIN Lookup OL on AA.OccLevelID = OL.LookupID
				LEFT JOIN Lookup OC on AA.OccCatID = OC.LookupID
				LEFT JOIN Lookup CT on AA.ContractTypeID = CT.LookupID
				left join (select ID,TempID as FinalizedByID from PerformanceMgmtComplete) pmc on AA.FinalContractID = pmc.ID
				left join (select UserID as usrID,ISNULL(FirstName,'') + ISNULL(' ' + Surname,'') as fnlsedBy from Users) fnl on pmc.FinalizedByID = fnl.usrID
				where 
				(@OccuCat = '0' OR CharIndex(',' + convert(varchar, OC.LookupID) + ',' ,  ',' + @OccuCat  + ',') > 0) 
				AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, OL.LookupID) + ',' ,  ',' + @OccuLevel + ',') > 0)
				AND (@ContractType = '0' OR CharIndex(',' + convert(varchar,CT.LookupID) + ',' ,  ',' + @ContractType + ',') > 0)
			) B
		) C
		WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start) OR @Length = -1);
	END
END
END
GO