SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_GetMessages_Details_Projects]
(@StaffID int)
as
BEGIN
--Created by		 :      Freddy Schlechter
--Created date       :      2019/07/16 18:30
--Last modified by   :      Freddy Schlechter
--Last modified      :      2019/07/16 18:30

SELECT 
P.ProjectID,
E.Company AS [Client],
P.ProjectNum AS [ProjectCode],
P.ProjectName AS [ProjectName],
P.DateStart AS [StartDate],
l.Value AS [ProjectStatus],
(select StatusColor from StatusViewColumn where ClassType = 'ProjectStatus' AND isListStatus = 1 AND StatusID = P.ProjectStateID AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [StatusColor]
FROM Projects P 
LEFT JOIN (SELECT * FROM ProjectManagers WHERE StaffID = @StaffID) PM 
ON P.ProjectID = PM.ProjectID 
Left Join Entity E
ON P.EntityID = E.EntityID
Left Join Lookup l
ON P.ProjectStateID = l.LookupID
LEFT JOIN Users u 
		ON PM.StaffID = u.StaffID
WHERE PM.StaffID is not null
AND isnull(P.IsComplete,0) = 0
END
GO