SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_GetMessages_Details_Tasks]
(@UserID int)
as

--Created by		 :      Freddy Schlechter
--Created date       :      2019/07/16 18:30
--Last modified by   :      Freddy Schlechter
--Last modified      :      2019/07/16 18:30

SELECT 
T.ticketID as TaskID,
E.Company AS [Client],
T.TicketID AS [TicketNo],
T.ReminderDateTime AS [DueDate],
L.Value AS [TicketStatus],
T.tSubj AS [TicketSubject],
(select StatusColor from StatusViewColumn where ClassType = 'taskStatus' AND isListStatus = 1 AND StatusID = T.tStatus AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [StatusColor]
FROM Tickets T
Left Join TicketAssignee TA
       ON T.ticketID = TA.TicketID
Left Join Lookup L
       ON T.tStatus = L.LookupID
Left Join Entity E
		ON T.EntityID = E.EntityID
LEFT JOIN Users u 
		ON TA.AssigneeID = u.UserID
WHERE TA.AssigneeID = @USERID
              AND ISNULL(isComplete,0) = 0    
			  AND T.IsMiTask = 1
GO