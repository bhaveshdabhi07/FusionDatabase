SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE Procedure [dbo].[SP_GetMessages_Details_Tickets_Updated] 
(@UserID int)
AS

--	Created By: Freddy Schlechter
--	Created Date: 05/09/2019
--	Modified By: 
--	Modified Date:

SELECT 
T.ticketID as TicketID,
E.Company AS [Client],
T.TicketID AS [TicketNo],
T.ReminderDateTime AS [DueDate],
L.Value AS [TicketStatus],
T.tSubj AS [TicketSubject],
(select StatusColor from StatusViewColumn where ClassType = 'TicketStatus' AND isListStatus = 1 AND StatusID = t.tStatus AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [StatusColor]

FROM Tickets T
Left Join Users U
ON U.UserID = T.userID
Left Join Staff S
ON U.StaffID = S.StaffID
Left Join Lookup L
       ON T.tStatus = L.LookupID
Left Join Entity E
ON T.EntityID = E.EntityID
WHERE U.UserID = @UserID
    AND ISNULL(isComplete,0) = 0    
AND ISNULL(T.IsMiTask,0) = 0  
AND T.LastModifiedBy <> U.UserID
GO