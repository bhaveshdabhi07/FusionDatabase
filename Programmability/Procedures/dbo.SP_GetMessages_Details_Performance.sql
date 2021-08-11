SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO





CREATE PROCEDURE [dbo].[SP_GetMessages_Details_Performance]
(@UserID int,
@SubType nvarchar(20),
@TempID int)
as
BEGIN
--Created by		 :      Bhavesh Dabhi
--Created date       :      2019/08/19 11:00
--Last modified by   :      
--Last modified      :      

SELECT
pmc.ID,
(CONVERT(varchar(50),pmc.Year) + ' - ' + (CONVERT(varchar(50),pmc.Year + 1))) as Cycle,
s.Firstname +' '+ s.Surname AS [StaffName],
STUFF((SELECT ', ' + (pu.Firstname+' '+ pu.Surname) FROM Users pu join PerformanceMgmtTeam ptu on pu.UserID = ptu.ProviderUserID
			where ptu.UserID = u.UserID AND ISNULL(ptu.ModuleType,1) = 1
			order by ISNULL(ptu.Position,2147483647)
			FOR XML PATH ('')), 1, 1, '') as Manager,
(CASE WHEN pmc.Section = 1 THEN 'Performance Contract' WHEN pmc.Section = 2 THEN 'Interim' ELSE 'Final' END) AS [Type],
(CASE WHEN pmc.Action = 'P' THEN 'Pending' WHEN pmc.Action = 'S' THEN 'Submitted' ELSE '' END) AS [Status],
pmc.CreateDate AS [CreateDate],
pmc.Year,
ISNULL(pmc.ContractType,0) as ContractType,
pmc.UserId
from PerformanceMgmtComplete pmc
join Users u on pmc.UserId = u.UserID
join Staff s on u.StaffID = s.StaffID
WHERE
 ((@SubType = 'P' AND pmc.UserId = @UserID) OR
 (@SubType = 'S' AND pmc.UserId IN (select UserID from PerformanceMgmtTeam where ProviderUserID = @UserID)))
AND pmc.Action = @SubType
AND pmc.Section = @TempID
END
GO