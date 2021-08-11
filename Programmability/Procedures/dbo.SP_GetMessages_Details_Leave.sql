SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_GetMessages_Details_Leave]
(@StaffID int)
as

--Created by		 :      Freddy Schlechter
--Created date       :      2019/05/13 13:30
--Last modified by   :      Freddy Schlechter
--Last modified      :      2019/11/28 19:30
--Comment			 :		Added where clause to exclude Inactive staff from Leave

SELECT 
	L.LeaveID,
	S.Firstname + ' ' + S.Surname AS [UserName],
	S.StaffPicture as StaffImage,
	LT.LeaveType AS LeaveTypeName,
	LP.LeavePeriod AS PeriodTypeName,
	L.NoDaysTaken AS NoDaysTaken,
	'Pending' AS LeaveStatus,
	(select StatusColor from StatusViewColumn svc join Lookup l on svc.StatusID = l.LookupID where l.Class = 'LeaveStatus' AND svc.ClassType = 'LeaveStatus' AND svc.isListStatus = 1 AND l.Value = 'Pending' AND (svc.UserID = (select UserID from Users where StaffID = @StaffID) OR svc.RoleID = (select UserlevelID from Users where StaffID = @StaffID))) as [StatusColor]
FROM Leave L
Left Join Staff S
ON L.UserID = S.StaffID
Left Join LeaveType LT
ON LT.LeaveTypeID = L.LeaveTypeID
Left Join LeavePeriod LP
ON LP.LeavePeriodID = L.PeriodTypeID
WHERE 
S.isActive = 1 AND
isnull(L.IsRejected,0) = 0 
AND isnull(L.IsGranted,0) = 0
AND 
(
(L.Appr1 = @StaffID AND isnull(L.IsAppr1,0) = 0)
OR
(L.Appr2 = @StaffID AND isnull(L.IsAppr1,0) = 1 AND isnull(L.IsAppr2,0) = 0 )
OR
(L.Appr3 = @StaffID AND isnull(L.IsAppr1,0) = 1 AND isnull(L.IsAppr2,0) = 1 AND isnull(L.IsAppr3,0) = 0)
)
GO