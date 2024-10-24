SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetMessages_Details_Jobs]
(@StaffID int)
as
BEGIN
--Created by		 :      Freddy Schlechter
--Created date       :      2019/07/16 18:30
--Last modified by   :      Freddy Schlechter
--Last modified      :      2019/07/16 18:30

SELECT
P.ProjectID as JobID,
P.ProjectNum AS [JobNo],
E.Company AS [ClientName],
P.ProjectName AS [JobName],
L.Value AS [JobStatus],
P.CustomerDueDate AS [DueDate],
P.DateStart AS [ScheduleDate],
(select StatusColor from StatusViewColumn where ClassType = 'ProjectState' AND isListStatus = 1 AND StatusID = P.ProjectStateID AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [StatusColor]
FROM Projects P 
LEFT JOIN (SELECT * FROM JobTechnician WHERE StaffID = @StaffID and IsEngineer is null) PM 
ON P.ProjectID = PM.ProjectID 
Left Join Entity E
ON P.EntityID = E.EntityID
Left Join Lookup L
ON P.ProjectStateID = L.LookupID 
Left Join Users u
ON PM.StaffID = u.StaffID 
WHERE PM.StaffID is not null
AND isnull(P.IsComplete,0) = 0 AND isnull(P.IsCanceled,0) = 0
AND P.isJob = 1
AND L.Value NOT LIKE '%Complete%'
AND L.Value NOT LIKE '%Cancel%'
END

GO