SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetFinalEvaluationDoc]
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
	@StaffStatus AS INT,
	@IsPerformanceContractManager AS BIT
)
AS

/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2018-11-05
Last modified by  :     BHAVESH DABHI
Last modified     :     2025-09-23
Comments          :     Fixed Final Review hyperlink tab.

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
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.Finally END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.Finally END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 32 THEN B.FinalizedBy END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 32 THEN B.FinalizedBy END desc
									  ) AS 'RowNumber',  * 
		FROM (
			select u.UserID,
			s.Firstname + ' '+s.Surname as StaffName,
			s.Firstname,
			s.Surname,
			s.StaffNum as StaffNumber,
			s.NickName as FullName,
			pc.Year, 
			RC.Value as ReportCategory,
			D.Value as Division,
			pc.ContractType as ContractTypeID,
			OL.Value as OccLevel, 
			OC.Value as OccCat,
			s.StaffID,
			RC.LookupID as ReportCategoryID,
			OL.LookupID as OccLevelID,
			OC.LookupID as OccCatID,
			s.Ext as DepartmentCode,
			P.Value as Position,
			(CASE WHEN s.isActive = 1 THEN 'Active' ELSE 'In Active' END) as StaffStatus,
			(CONVERT(varchar(50),pc.Year) + ' - ' + (CONVERT(varchar(50),pc.Year + 1))) as DisplayYear,
			('Pending Approval' + '~' +  ISNULL(convert(varchar,(select top 1 Date from PerformanceContractStatus_Log where ContractID = pc.ID order by Date desc), 0),'') + '~' + Convert(varchar,ISNULL(pc.ContractType,0))
			+ '~' + Convert(varchar,pc.CreateDate,0)) as Finally,
			STUFF((SELECT ', ' + (pu.Firstname+' '+ pu.Surname) FROM Users pu join PerformanceMgmtTeam ptu on pu.UserID = ptu.ProviderUserID
			where ptu.UserID = u.UserID AND ptu.ModuleType = (CASE WHEN ptu.ModuleType is null AND 1 = 1 THEN ptu.ModuleType ELSE 1 END)
			order by ISNULL(ptu.Position,2147483647)
			FOR XML PATH ('')), 1, 1, '') as Manager,
			pc.ID as FinalContractID,
			CT.Value as ContractType,
			fnl.fnlsedBy as FinalizedBy
			from PerformanceMgmtComplete pc 
			JOIN Users u on pc.UserId = u.UserID
			JOIN Staff s on u.StaffID = s.StaffID
			left join (select UserID as usrID,ISNULL(FirstName,'') + ISNULL(' ' + Surname,'') as fnlsedBy from Users) fnl on pc.TempID = fnl.usrID
			LEFT JOIN Lookup OL on s.OccLevel = OL.LookupID
			LEFT JOIN Lookup OC on s.OccCat = OC.LookupID
			LEFT JOIN Lookup D on s.Departmentid = D.LookupID
			LEFT JOIN Lookup P on s.position = P.LookupID
			LEFT JOIN Lookup RC on s.ProjectReportCategoryID = RC.LookupID
			left join Lookup CT on pc.ContractType = CT.LookupID
			where pc.Section = 3 AND pc.Action = 'PA'
			AND s.isActive = (CASE WHEN @StaffStatus IS NULL THEN 1 ELSE @StaffStatus END) AND pc.UserId = (CASE WHEN @UserID is not null THEN @UserID ELSE pc.UserId END)
			AND s.ContractType is not null
			AND (@DivisionIds = '0' OR CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0) 
			AND (@StaffName IS NULL OR (S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%' OR S.StaffNum LIKE '%'+ @StaffName +'%')) 
			AND (@DepartmentCode IS NULL OR S.Ext LIKE '%'+ @DepartmentCode +'%')
			AND (@Cycle IS NULL OR (CONVERT(varchar(50),pc.Year) + '-' + (CONVERT(varchar(50),pc.Year + 1))) LIKE '%'+ @Cycle +'%')
			AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, OC.LookupID) + ',' ,  ',' + @OccuCat  + ',') > 0) 
			AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, OL.LookupID) + ',' ,  ',' + @OccuLevel + ',') > 0)
			AND (@Position = '0' OR CharIndex(',' + convert(varchar, P.LookupID) + ',' ,  ',' + @Position + ',') > 0)
			AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
			AND (@ContractType = '0' OR CharIndex(',' + convert(varchar,pc.ContractType) + ',' ,  ',' + @ContractType + ',') > 0) 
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
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.Finally END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.Finally END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 32 THEN B.FinalizedBy END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 32 THEN B.FinalizedBy END desc
										  ) AS 'RowNumber',  * 
			FROM (
				select u.UserID,
				s.Firstname + ' '+s.Surname as StaffName,
				s.Firstname,
				s.Surname,
				s.StaffNum as StaffNumber,
				s.NickName as FullName,
				pc.Year, 
				RC.Value as ReportCategory,
				D.Value as Division,
				pc.ContractType as ContractTypeID,
				OL.Value as OccLevel, 
				OC.Value as OccCat,
				s.StaffID,
				RC.LookupID as ReportCategoryID,
				OL.LookupID as OccLevelID,
				OC.LookupID as OccCatID,
				s.Ext as DepartmentCode,
				P.Value as Position,
				(CASE WHEN s.isActive = 1 THEN 'Active' ELSE 'In Active' END) as StaffStatus,
				(CONVERT(varchar(50),pc.Year) + ' - ' + (CONVERT(varchar(50),pc.Year + 1))) as DisplayYear,
				('Pending Approval' + '~' +  ISNULL(convert(varchar,(select top 1 Date from PerformanceContractStatus_Log where ContractID = pc.ID order by Date desc), 0),'') + '~' + Convert(varchar,ISNULL(pc.ContractType,0))
				+ '~' + Convert(varchar,pc.CreateDate,0)) as Finally,
				STUFF((SELECT ', ' + (pu.Firstname+' '+ pu.Surname) FROM Users pu join PerformanceMgmtTeam ptu on pu.UserID = ptu.ProviderUserID
				where ptu.UserID = u.UserID AND ptu.ModuleType = (CASE WHEN ptu.ModuleType is null AND 1 = 1 THEN ptu.ModuleType ELSE 1 END)
				order by ISNULL(ptu.Position,2147483647)
				FOR XML PATH ('')), 1, 1, '') as Manager,
				pc.ID as FinalContractID,
				CT.Value as ContractType,
				fnl.fnlsedBy as FinalizedBy
				from UserDivisions ud 
				JOIN UserDivisions udd on udd.DivisionID = ud.DivisionID
				JOIN Users u on u.UserID = udd.UserID
				JOIN Staff s on u.StaffID = s.StaffID
				JOIN PerformanceMgmtComplete pc on pc.UserId = u.UserID
				left join (select UserID as usrID,ISNULL(FirstName,'') + ISNULL(' ' + Surname,'') as fnlsedBy from Users) fnl on pc.TempID = fnl.usrID
				LEFT JOIN Lookup OL on s.OccLevel = OL.LookupID
				LEFT JOIN Lookup OC on s.OccCat = OC.LookupID
				LEFT JOIN Lookup D on s.Departmentid = D.LookupID
				LEFT JOIN Lookup P on s.position = P.LookupID
				LEFT JOIN Lookup RC on s.ProjectReportCategoryID = RC.LookupID
				left join Lookup CT on pc.ContractType = CT.LookupID
				where pc.Section = 3 AND pc.Action = 'PA'  and ud.UserID = @LoggedInUser AND pc.UserId = (CASE WHEN @UserID is not null THEN @UserID ELSE pc.UserId END)
				AND s.ContractType is not null
				AND (@DivisionIds = '0' OR CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0) 
				AND (@StaffName IS NULL OR (S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%' OR S.StaffNum LIKE '%'+ @StaffName +'%')) 
				AND (@DepartmentCode IS NULL OR S.Ext LIKE '%'+ @DepartmentCode +'%')
				AND (@Cycle IS NULL OR (CONVERT(varchar(50),pc.Year) + '-' + (CONVERT(varchar(50),pc.Year + 1))) LIKE '%'+ @Cycle +'%')
				AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, OC.LookupID) + ',' ,  ',' + @OccuCat  + ',') > 0) 
				AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, OL.LookupID) + ',' ,  ',' + @OccuLevel + ',') > 0)
				AND (@Position = '0' OR CharIndex(',' + convert(varchar, P.LookupID) + ',' ,  ',' + @Position + ',') > 0)
				AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
				AND (@ContractType = '0' OR CharIndex(',' + convert(varchar,pc.ContractType) + ',' ,  ',' + @ContractType + ',') > 0) 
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
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.Finally END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.Finally END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 32 THEN B.FinalizedBy END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 32 THEN B.FinalizedBy END desc
										  ) AS 'RowNumber',  * 
			FROM (
				select u.UserID,
				s.Firstname + ' '+s.Surname as StaffName,
				s.Firstname,
				s.Surname,
				s.StaffNum as StaffNumber,
				s.NickName as FullName,
				pc.Year, 
				RC.Value as ReportCategory,
				D.Value as Division,
				pc.ContractType as ContractTypeID,
				OL.Value as OccLevel, 
				OC.Value as OccCat,
				s.StaffID,
				RC.LookupID as ReportCategoryID,
				OL.LookupID as OccLevelID,
				OC.LookupID as OccCatID,
				s.Ext as DepartmentCode,
				P.Value as Position,
				(CASE WHEN s.isActive = 1 THEN 'Active' ELSE 'In Active' END) as StaffStatus,
				(CONVERT(varchar(50),pc.Year) + ' - ' + (CONVERT(varchar(50),pc.Year + 1))) as DisplayYear,
				('Pending Approval' + '~' +  ISNULL(convert(varchar,(select top 1 Date from PerformanceContractStatus_Log where ContractID = pc.ID order by Date desc), 0),'') + '~' + Convert(varchar,ISNULL(pc.ContractType,0))
				+ '~' + Convert(varchar,pc.CreateDate,0)) as Finally,
				STUFF((SELECT ', ' + (pu.Firstname+' '+ pu.Surname) FROM Users pu join PerformanceMgmtTeam ptu on pu.UserID = ptu.ProviderUserID
				where ptu.UserID = u.UserID AND ptu.ModuleType = (CASE WHEN ptu.ModuleType is null AND 1 = 1 THEN ptu.ModuleType ELSE 1 END)
				order by ISNULL(ptu.Position,2147483647)
				FOR XML PATH ('')), 1, 1, '') as Manager,
				pc.ID as FinalContractID,
				CT.Value as ContractType,
				fnl.fnlsedBy as FinalizedBy
				from PerformanceMgmtComplete pc 
				JOIN Users u on pc.UserId = u.UserID
				LEFT JOIN (select * from PerformanceMgmtTeam pt where pt.ModuleType = (CASE WHEN pt.ModuleType is null AND @ModuleType = 1 THEN pt.ModuleType ELSE @ModuleType END)) pmt on u.UserID = pmt.UserID
				JOIN Staff s on u.StaffID = s.StaffID
				LEFT JOIN Lookup OL on s.OccLevel = OL.LookupID
				LEFT JOIN Lookup OC on s.OccCat = OC.LookupID
				LEFT JOIN Lookup D on s.Departmentid = D.LookupID
				LEFT JOIN Lookup P on s.position = P.LookupID
				LEFT JOIN Lookup RC on s.ProjectReportCategoryID = RC.LookupID
				left join Lookup CT on pc.ContractType = CT.LookupID
				left join (select UserID as usrID,ISNULL(FirstName,'') + ISNULL(' ' + Surname,'') as fnlsedBy from Users) fnl on pc.TempID = fnl.usrID
				where pc.Section = 3 AND pc.Action = 'PA'
				AND s.isActive = (CASE WHEN @StaffStatus IS NULL THEN 1 ELSE @StaffStatus END) 
				AND ((ISNULL(@IsPerformanceContractManager,0) = 1 AND (pmt.ProviderUserID = @LoggedInUser OR u.UserID = @LoggedInUser)) OR (ISNULL(@IsPerformanceContractManager,0) = 0 AND u.UserID = @LoggedInUser)) 
				AND pc.UserId = (CASE WHEN @UserID is not null THEN @UserID ELSE pc.UserId END)
				AND s.ContractType is not null
				AND (@DivisionIds = '0' OR CharIndex(',' + convert(varchar, S.Departmentid) +',' ,  ',' + @DivisionIds + ',') > 0) 
				AND (@StaffName IS NULL OR (S.Firstname + ' ' + S.Surname LIKE '%'+ @StaffName +'%' OR S.StaffNum LIKE '%'+ @StaffName +'%')) 
				AND (@DepartmentCode IS NULL OR S.Ext LIKE '%'+ @DepartmentCode +'%') 
				AND (@Cycle IS NULL OR (CONVERT(varchar(50),pc.Year) + '-' + (CONVERT(varchar(50),pc.Year + 1))) LIKE '%'+ @Cycle +'%')
				AND (@OccuCat = '0' OR CharIndex(',' + convert(varchar, OC.LookupID) + ',' ,  ',' + @OccuCat  + ',') > 0) 
				AND (@OccuLevel = '0' OR CharIndex(',' + convert(varchar, OL.LookupID) + ',' ,  ',' + @OccuLevel + ',') > 0)
				AND (@Position = '0' OR CharIndex(',' + convert(varchar, P.LookupID) + ',' ,  ',' + @Position + ',') > 0)
				AND (@ReportCategory = '0' OR CharIndex(',' + convert(varchar, S.ProjectReportCategoryID) + ',' ,  ',' + @ReportCategory + ',') > 0)
				AND (@ContractType = '0' OR CharIndex(',' + convert(varchar,pc.ContractType) + ',' ,  ',' + @ContractType + ',') > 0) 
			) B
		) C
		WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start) OR @Length = -1);
	END
END
END
GO