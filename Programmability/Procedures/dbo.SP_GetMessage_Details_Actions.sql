SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_GetMessage_Details_Actions] (
@UserID int,
@Type int)
AS
--DECLARE @UserID int
--SET @UserID = 1
--DECLARE @StaffID int
--SET @StaffID = 1
--Created by         :      Freddy Schlechter
--Created date             :      2019/06/27 19:26
--Last modified by   :      Bhavesh Dabhi
--Last modified            :       2020/09/02 18:00
--Comments				   : Added ticket id in list
BEGIN
SELECT DISTINCT
A.ActivityID,
E.Company AS [CompanyName],
EC.FirstName + ' ' + EC.Surname AS [ContactName],
LG.Value AS [ActionGroup],
A.TIcketID,
A.JobID,
(select TOP 1 StatusColor from StatusViewColumn where ClassType = 'actiongroup' AND isListStatus = 1 AND StatusID = A.ActionSectionID AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [ActGroupColor],
LT.Value AS [ActionType],
(select TOP 1 Color from ActionStatusMapping where ClassType = 'activity type' AND StatusID = A.ActivityTypeID AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [ActTypeColor],
LS.Value AS [ActionStatus],
(select TOP 1 Color from ActionStatusMapping where ClassType = 'actoutcome' AND  StatusID = A.ActivityOutcomeID AND ActionGroupID = A.ActionSectionID AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [ActStatusColor]
FROM Activity A
Left Join Entity E
ON A.EntityID = E.EntityID
Left Join EntityContact EC
ON A.EntityContactID = EC.EntityContactID
Left Join Lookup LG
ON A.ActionSectionID = LG.LookupID AND LG.Class = 'actiongroup'
Left Join Lookup LT
ON A.ActivityTypeID = LT.LookupID AND LT.Class = 'activity type'
Left Join Lookup LS
ON A.ActivityOutcomeID = LS.LookupID AND LS.Class = 'ActOutcome'
LEFT JOIN (SELECT ActivityID,  max(ActivityOutcomeLogID) as [ActivityOutcomeLogID]  FROM ActivityOutcomeLog GROUP BY ActivityID) AOLM
ON A.ActivityID = AOLM.ActivityID
LEFT JOIN (SELECT ActivityOutcomeLogID, NewOutcomeID as [StatusID], [DateChanged] as [Date] FROM ActivityOutcomeLog) AOL
ON AOLM.ActivityOutcomeLogID= AOL.ActivityOutcomeLogID
LEFT JOIN (SELECT * FROM Lookup where Class = 'ActOutcome') L
ON AOL.StatusID = L.LookupID
LEFT JOIN (SELECT * FROM  ActivityAssignee WHERE AssigneeID = @UserID ) AA
ON A.ActivityID = AA.ActivityID
LEFT JOIN Users u on AA.AssigneeID = u.UserID
WHERE isnull(A.isComplete,0) = 0
AND AA.AssigneeID is not null
AND ((@Type = 2)
OR (@Type = 1 AND isnull(L.TimeToExpiry,0) <> 0 AND DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,AOL.[Date])  < dateAdd(hour,-1, getdate())))
END
GO