SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetMessages_Details_Jobs]
(@StaffID int,
@IsAdmin bit)
as
BEGIN
--Created by		 :      Freddy Schlechter
--Created date       :      2019/07/16 18:30
--Last modified by   :      Mubin Saiyed
--Last modified      :      2025/08/28

DECLARE @userID int
DECLARE @roleID int 
select top 1 @userID=UserID,@roleID = UserlevelID from Users where StaffID = @StaffID
SELECT
P.ProjectID as JobID,
P.ProjectNum AS [JobNo],
E.Company AS [ClientName],
P.ProjectName AS [JobName],
L.Value AS [JobStatus],
P.CustomerDueDate AS [DueDate],
P.DateStart AS [ScheduleDate],
(select top 1 StatusColor from StatusViewColumn where ClassType = 'ProjectState' AND isListStatus = 1 AND StatusID = P.ProjectStateID AND (UserID = @userID OR RoleID = @roleID)) as [StatusColor]
FROM Projects P 
LEFT JOIN (SELECT * FROM JobTechnician WHERE StaffID = @StaffID and IsTechnician=1) PM 
ON P.ProjectID = PM.ProjectID 
Left Join Entity E
ON P.EntityID = E.EntityID
Left Join Lookup L
ON P.ProjectStateID = L.LookupID 
Left Join Users u
ON PM.StaffID = u.StaffID 
Left Join (select DivisionID from UserDivisions where UserID=@userID and DivisionID is not null) ud
ON ud.DivisionID = p.DivID 
Left Join (select LookupID from ClientUserConfig where UserID=@userID and Type='JobType' and LookupID is not null) jt
ON jt.LookupID = p.ProjectTypeID 
Left Join (select LookupID from ClientUserConfig where UserID=@userID and Type='JobStatus' and LookupID is not null) js
ON js.LookupID = p.ProjectStateID 
WHERE PM.StaffID is not null
AND isnull(P.IsComplete,0) = 0 AND isnull(P.IsCanceled,0) = 0
AND P.isJob = 1
AND L.Value NOT LIKE '%Complete%'
AND L.Value NOT LIKE '%Cancel%'
and (@IsAdmin=1 or (ud.DivisionID is not null and jt.LookupID is not null and js.LookupID is not null))
END
GO