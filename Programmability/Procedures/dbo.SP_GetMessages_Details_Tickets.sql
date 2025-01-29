SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetMessages_Details_Tickets]
(@UserID int,
@Type int)
as

--Created by	:      Freddy Schlechter
--Created date       :      2019/07/16 18:30
--Last modified by   :      Bhavesh Dabhi
--Last modified      :      2025/01/29 12:30

DECLARE @StaffID int
DECLARE @RoleID int
Select top 1 @StaffID = StaffID,@RoleID = UserlevelID From Users Where UserID = @UserID


IF @Type = 1
BEGIN
SELECT 
T.ticketID as TicketID,
E.Company AS [Client],
T.TicketID AS [TicketNo],
T.ReminderDateTime AS [DueDate],
L.Value AS [TicketStatus],
T.tSubj AS [TicketSubject],
(select top 1 StatusColor from StatusViewColumn where ClassType = 'TicketStatus' AND isListStatus = 1 AND StatusID = t.tStatus AND (UserID = @USERID OR RoleID = @RoleID)) as [StatusColor]
FROM Tickets T
Left Join Users U
ON T.USerID = U.UserID
Left Join Lookup L
       ON T.tStatus = L.LookupID
Left Join Entity E
ON T.EntityID = E.EntityID
Left Join Staff S
ON S.StaffID = U.StaffID
WHERE U.UserID = @USERID
              AND ISNULL(isComplete,0) = 0    
  AND ISNULL(T.IsMiTask,0) = 0 
END

IF @Type = 2
BEGIN


SELECT
T.ticketID as TicketID,
E.Company AS [Client],
T.TicketID AS [TicketNo],
T.ReminderDateTime AS [DueDate],
L.Value AS [TicketStatus],
T.tSubj AS [TicketSubject],
(select top 1 StatusColor from StatusViewColumn where ClassType = 'TicketStatus' AND isListStatus = 1 AND StatusID = t.tStatus AND (UserID = @UserID OR RoleID = @RoleID)) as [StatusColor]

FROM Tickets T
Left Join TicketReportAssignee TA
ON T.TicketID = TA.TicketID
Left Join Entity E
ON T.EntityID = E.EntityID
Left Join (Select * From Lookup where Class = 'TicketStatus') L
ON T.tStatus = L.LookupID
Left Join Staff S
ON TA.AssigneeID = S.StaffID
Left Join USers U
ON U.StaffID = S.StaffID
WHERE S.StaffID = @StaffID
    AND ISNULL(isComplete,0) = 0    
AND ISNULL(T.IsMiTask,0) = 0  

END

IF @Type = 3
BEGIN


SELECT
T.ticketID as TicketID,
E.Company AS [Client],
T.TicketID AS [TicketNo],
T.ReminderDateTime AS [DueDate],
L.Value AS [TicketStatus],
T.tSubj AS [TicketSubject],
(select top 1 StatusColor from StatusViewColumn where ClassType = 'TicketStatus' AND isListStatus = 1 AND StatusID = t.tStatus AND (UserID = @UserID OR RoleID = @RoleID)) as [StatusColor]

FROM Tickets T
Left Join TicketReportAssignee TA
ON T.TicketID = TA.TicketID
Left Join Entity E
ON T.EntityID = E.EntityID
Left Join (Select * From Lookup where Class = 'TicketStatus') L
ON T.tStatus = L.LookupID
Left Join Staff S
ON TA.AssigneeID = S.StaffID
Left Join USers U
ON U.StaffID = S.StaffID
WHERE U.UserID = @UserID
    AND ISNULL(isComplete,0) = 0    
AND ISNULL(T.IsMiTask,0) = 0  

END
GO