SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetMessages_Details_JobsManager]
(@StaffID int)
as
BEGIN
--Created by		 :      Freddy Schlechter
--Created date       :      2020/04/28 14:30
--Last modified by   :      dylan auton
--Last modified      :      2022/01/24

SELECT
P.ProjectID as JobID,
P.ProjectNum AS [JobNo],
E.Company AS [ClientName],
P.ProjectName AS [JobName],
L.Value AS [JobStatus],
P.CustomerDueDate AS [DueDate],
P.DateStart AS [ScheduleDate],
(select TOP 1 StatusColor from StatusViewColumn where ClassType = 'ProjectState' AND isListStatus = 1 AND StatusID = P.ProjectStateID AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [StatusColor]
FROM Projects P 
Left Join Entity E
ON P.EntityID = E.EntityID
Left Join (SElect * From Lookup where Class = 'ProjectState') L
ON P.ProjectStateID = L.LookupID
Left Join Users u
ON P.ProjectManagerID = u.StaffID 
WHERE P.ProjectManagerID is not null
AND P.ProjectManagerID = @StaffID
AND L.Value NOT LIKE '%Complete%'
AND L.Value NOT LIKE '%Cancel%'
AND isnull(P.IsComplete,0) = 0 AND isnull(P.IsCanceled,0) = 0
AND P.isJob = 1
END
GO