SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO





CREATE VIEW [dbo].[V_RPT_Tickets_Current]
as 

SELECT 
T.ticketID AS [Ticket ID],
ISNULL(LD.Value,'') as [Division],
ISNULL(E.Company,'') AS [Company],
ISNULL(HE.Company,'') AS [Holding Company],
ISNULL([SalesRep],'') AS [Sales Rep],
ISNULL(EC.Contact,'') AS [Contact],
ISNULL(E.Switchboard,'') AS Switchboard,
ISNULL(E.Fax,'') AS [Fax], Email,
ISNULL(LT.Value,'') AS [Ticket Type],
ISNULL(LS.Value,'') AS [Current Status],
ISNULL(EAD.Region,'') AS [Region],
ISNULL(LB.Firstname,'') + ' ' + ISNULL(LB.Surname,'') AS [Logged By],
CONVERT(VARCHAR,T.DateCaptured,111) AS [Date Captured],
CONVERT(VARCHAR,T.DateCaptured,108) AS [Time Captured],
ISNULL(U.Firstname,'') + ' ' + ISNULL(U.Surname,'') AS [Assigned To],
T.ReminderDateTime AS [Assigned Date and Time],
tMessage as [Details]
FROM Tickets T
LEFT JOIN (SELECT UserID, FirstName ,Surname FROM Users) LB ON LB.UserID = T.LogByID
LEFT JOIN (SELECT UserID, FirstName, Surname FROM Users) U ON U.UserID = T.UserID
LEFT JOIN (SELECT EntityID, Company,Switchboard,Fax,AccountNum, AlternateCompanyID,SalesConsID FROM Entity) E ON E.EntityID = T.EntityID
LEFT JOIN (SELECT EntityID, Company,Switchboard,Fax,AccountNum,SalesConsID FROM Entity) HE ON E.AlternateCompanyID = HE.EntityID
LEFT JOIN (SELECT Region,Entityaddressid,EntityID,AddressType  FROM EntityAddress) EAD ON E.EntityID = EAD.EntityID 
AND ead.EntityAddressID = (SELECT MAX(entityaddressid) FROM entityaddress where addresstype like '%physical%' and entityid = e.entityid) and  ead.AddressType like '%Physical%'
LEFT JOIN (SELECT TicketID, MAX(TicketContID) AS [TicketContID] FROM TicketContacts GROUP by TicketID ) TC	ON T.TicketID = TC.TicketID
LEFT JOIN (SELECT TicketContID, EntityContactID FROM TicketContacts ) TC2 ON TC.TicketContID = TC2.TicketContID
LEFT JOIN (SELECT  EntityContactID, ISNULL(Firstname,'') + ' ' + ISNULL(surname,'') AS [Contact], Email FROM EntityContact) EC ON TC2.EntitycontactID = EC.EntityContactID 
LEFT JOIN Lookup LS ON LS.LookupID = t.tStatus
LEFT JOIN Lookup LD ON T.DivID = LD.LookupID
LEFT JOIN Lookup LT ON T.TicketType = LT.LookupID
LEFT JOIN (SELECT StaffID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [SalesRep] FROM Staff) S ON isnull(E.SalesConsID, HE.SalesConsID) = S.StaffID
WHERE DateCaptured BETWEEN convert(datetime,convert(varchar,year(getdate())) + '/' + convert(varchar,Month(Getdate())) + '/01 00:00:00') AND getdate()





GO