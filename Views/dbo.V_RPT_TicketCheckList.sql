SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_RPT_TicketCheckList]
AS
SELECT [TicketID],[Ticket No],[Date Captured],[Time Captured],[Logged By],[Assigned To],[Assigned Date and Time],[Holding Company], [Company],[Reference],
[Call Type],[Ticket Type],[Severity], [Severity Escalation],[Current Status],[Problem Type],[Job],[Client Order Number],
	Switchboard,[Fax],[Send Email],[Send SMS],[Machine type],[Model],[Division],[Ticket Duration],[Dispatch Date/Time],
	[Arrival Time],[Stock Code],[Serial Number],[Support Document Added], Questions, Answer
FROM (
	Select 
        l.Value as Severity,
	T.TicketID,
	T.TicketID AS [Ticket No],
	Convert(Varchar,DateCaptured,111) as [Date Captured],
	Convert(Varchar,DateCaptured,108) as [Time Captured],
	isnull(lb.Firstname,'') + ' ' + isnull(lb.Surname,'') as [Logged By],
	isnull(u.Firstname,'') + ' ' + isnull(u.Surname,'') as [Assigned To],
	ReminderDateTime As [Assigned Date and Time],
	E.Company as [Holding Company],
	EA.Company as [Company],
	CallType as [Call Type],
	TicketType as [Ticket Type],
	dbo.fn_GetTicketEscalation(Severity) as [Severity Escalation],
	tStatus as [Current Status],
	ProbType as [Problem Type],
	convert(varchar,P.JobNo) + ' : ' + 'ProjectName' as [Job],
	T.DivID,
	T.UserID,
	T.LogByID,
	T.DateCaptured,
	T.DateCompleted,
	T.DispatchDate,
	T.ClientPO as [Client Order Number],
	Reference,
	ISNULL(EA.Switchboard,E.Switchboard) as Switchboard,
	ISNULL(EA.Fax,E.Fax) as [Fax],
	ISNULL(EA.AccountNum, E.AccountNum) as [Branch Code],
	tMessage as [Problem Details],
	Case when isnull(SendEmail,0) = 0 then 'No' else 'Yes' end as [Send Email],
	Case when isnull(SendSMS,0) = 0 then 'No' else 'Yes' end as [Send SMS],
	LM.Value as [Machine type],
	LLM.Value as [Model],
	LD.Value as [Division],
	DATEDIFF(hour,T.DateCaptured,T.DateCompleted) as [Ticket Duration],
	DispatchDate as [Dispatch Date/Time],
	ArrivalDate as [Arrival Time],
	S.StockCode as [Stock Code],
	T.SerialNum as [Serial Number],
	Case when SuppDocAdded = 1 then 'Yes' else 'No' end as [Support Document Added],
	iSNULL(isComplete,0) as isComplete,
	JCL.Questions,
	CASE WHEN ISNULL(isUncertain,0) = 1 THEN 'Uncertain' ELSE
		CASE WHEN ISNULL(IsYes,0) = 1 THEN 'Yes' ELSE 'No' END
	END as Answer
from Tickets T
Left join (SELECT EntityID, Company,Switchboard,Fax,AccountNum FROM Entity) E on E.EntityID = T.EntityID
Left join (SELECT EntityID, Company,Switchboard,Fax,AccountNum FROM Entity) EA on EA.EntityID = T.AddEntityID
Left join (SELECT UserID, FirstName ,Surname  FROM Users) lb on lb.UserID = T.LogByID
Left join (SELECT UserID, FirstName, Surname FROM Users) u on u.UserID = T.UserID
Left join (SELECT lookupid, value from lookup where class like 'StockType') LM on T.StockTypeID = LM.LookupID
Left Join (SELECT LinkLookupID, Value from LinkLookup where class like 'StockSubType') LLM on SubStockTypeID = LLM.LinkLookupID
Left join (SELECT lookupid, value from lookup) LD on T.DivID = LD.LookupID
Left join (SELECT StockID, StockCode, StockDescription  FROM AccStock) s on s.StockID = T.StockID
LEFT JOIN (SELECT max(ProjectID) as [JobNo], TicketID as [TickID] FROM Projects GROUP BY TicketID ) P ON T.TicketID = P.TickID
LEFT JOIN (SELECT ProjectName, ProjectID FROM Projects) PN ON P.JobNo = PN.ProjectID
LEFT JOIN Lookup L on L.LookupID = t.SeverityID and L.Class = 'TicketSeverity'
LEFT JOIN JobCheckList JCL ON JCL.TicketID = T.TicketID
WHERE JCL.JobChecklistID IS NOT NULL
) A 
GO