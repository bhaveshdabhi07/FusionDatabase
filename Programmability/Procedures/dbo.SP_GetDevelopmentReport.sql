SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetDevelopmentReport]
AS
BEGIN	
	select u.UserID,u.FirstName + ' '+u.Surname as StaffName,s.NickName as FullName,pc.Year,
			(CONVERT(varchar(50),pc.Year) + ' - ' + (CONVERT(varchar(50),pc.Year + 1))) as DisplayYear,
			ISNULL((select TOP 1 (CASE 
			WHEN Action = 'A' THEN 'Completed'
			WHEN Action = 'S' THEN 'Submitted'
			ELSE 'Pending' END) + '~' +  ISNULL(convert(varchar,(select top 1 Date from PerformanceContractStatus_Log where ContractID = pmcc.ID order by Date desc), 0),'')
			from PerformanceMgmtComplete pmcc 
			 where Year = pc.Year and pmcc.UserId = pc.UserId and pmcc.Section = 1 order by pmcc.CreateDate desc),'Pending') as Contract,
			ISNULL((select TOP 1 (CASE 
			WHEN Action = 'A' THEN 'Completed'
			WHEN Action = 'S' THEN 'Submitted'
			ELSE 'Pending' END) + '~' +  ISNULL(convert(varchar,(select top 1 Date from PerformanceContractStatus_Log where ContractID = pmci.ID order by Date desc), 0),'')
			from PerformanceMgmtComplete pmci
			 where Year = pc.Year and pmci.UserId = pc.UserId and pmci.Section = 2 order by pmci.CreateDate desc),'Pending') as Interim,
			ISNULL((select TOP 1 (CASE 
			WHEN Action = 'A' THEN 'Completed'
			WHEN Action = 'S' THEN 'Submitted'
			ELSE 'Pending' END) + '~' +  ISNULL(convert(varchar,(select top 1 Date from PerformanceContractStatus_Log where ContractID = pmcf.ID order by Date desc), 0),'')
			from PerformanceMgmtComplete pmcf
			 where Year = pc.Year and pmcf.UserId = pc.UserId and pmcf.Section = 3 order by pmcf.CreateDate desc),'Pending') as Finally,
			STUFF((SELECT ', ' + (pu.Firstname+' '+ pu.Surname) FROM Users pu join PerformanceMgmtTeam ptu on pu.UserID = ptu.ProviderUserID
			where ptu.UserID = u.UserID AND ptu.ModuleType = (CASE WHEN ptu.ModuleType is null AND 1 = 1 THEN ptu.ModuleType ELSE 1 END)
			order by pu.Firstname,pu.Surname
			FOR XML PATH ('')), 1, 1, '') as Manager,
			ISNULL(D.Value,'') as Division,
			pcnq.Question,
			pcna.Answer
			from PerformanceMgmtComplete pc 
			JOIN Users u on pc.UserId = u.UserID
			JOIN Staff s on u.StaffID = s.StaffID
			LEFT JOIN Lookup D on s.Departmentid = D.LookupID
			LEFT JOIN PerformanceMgmtContractNav pcn on s.OccCat = pcn.OccCat and s.OccLevel = pcn.OccLevel
			LEFT JOIN PerformanceMgmtContractNavQuestion pcnq on pcn.ID = pcnq.NavID
			LEFT JOIN PerformanceMgmtContractNavAnswer pcna on pcnq.ID = pcna.NavQuestionID and pcna.UserID = pc.UserId and pcna.ContractYear = pc.Year
			where s.isActive = 1
			AND pcnq.Question is not null
			AND pc.Year >= YEAR(GETDATE())
			group by pc.Year, pc.UserId,u.UserID,u.FirstName,u.Surname,D.Value,s.NickName,pcnq.Question,pcna.Answer
END
GO