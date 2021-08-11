SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_TICKET]
AS
Select TicketID,TicketID AS [TicketNo],DivID,contactID,Convert(Varchar,DateCaptured,111) as [DateCaptured], Convert(Varchar,DateCompleted,111) as [DateCompleted],
Convert(Varchar,DateCaptured,108) as [TimeCaptured],LogByID,  
isnull(lb.Firstname,'') + ' ' + isnull(lb.Surname,'') as [LoggedBy], T.userID,  
isnull(u.Firstname,'') + ' ' + isnull(u.Surname,'') as [AssignedTo],ReminderDateTime As [AssignedDateandTime],
E.Company, T.EntityID,  CallType as [CallType],TicketType as [TicketType],Severity,
ProbType as [ProblemType], convert(varchar,P.JobNo) + ' : ' + 'ProjectName' as [Job] ,
ENT.accountnum, ENT.Switchboard, ENT.Fax, ClientPO, tMessage, ReminderDateTime, T.tStatus, L.Value AS [CurrentStatus]
from Tickets T  
Left join Entity E on E.EntityID = T.EntityID  
Left join Users lb on lb.UserID = T.LogByID  
Left join Users u on u.UserID = T.UserID  
Left join AccStock s on s.StockID = T.StockID  
LEFT JOIN (SELECT max(ProjectID) as [JobNo], TicketID as [TickID] FROM Projects GROUP BY TicketID ) P ON T.TicketID = P.TickID  
LEFT JOIN (SELECT ProjectName, ProjectID FROM Projects) PN ON P.JobNo = PN.ProjectID
LEFT JOIN (SELECT accountnum, EntityID, Switchboard, Fax FROM entity) ENT ON ENT.EntityID = T.EntityID
LEFT JOIN Lookup L ON L.LookupID = T.tStatus
GO