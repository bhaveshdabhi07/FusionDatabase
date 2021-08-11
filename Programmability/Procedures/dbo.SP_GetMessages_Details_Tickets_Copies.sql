SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Procedure [dbo].[SP_GetMessages_Details_Tickets_Copies]
(@UserID int)
AS

-- Created By: Freddy Schlechter
-- Created Date: 2020/06/22
-- Modified By: 
-- Modified Date: 

SELECT
T.ticketID as TicketID,
E.Company AS [Client],
T.TicketID AS [TicketNo],
T.ReminderDateTime AS [DueDate],
L.Value AS [TicketStatus],
T.tSubj AS [TicketSubject],
(select StatusColor from StatusViewColumn where ClassType = 'TicketStatus' AND isListStatus = 1 AND StatusID = t.tStatus AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [StatusColor]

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
GO