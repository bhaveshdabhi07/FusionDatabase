SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_TicketStatusLogReport] 
AS
 
SELECT TOP 100 PERCENT

  [K].[Ticket No],
  [K].[Logged By],
  [K].[Changed From],
  [K].[Changed To],
  [K].[Assigned To],
  [K].[Date Changed]

FROM(
  SELECT DISTINCT
    ISNULL(TT.value2,'') + CONVERT(VARCHAR, TL.TicketID) AS [Ticket No],
    NULL AS [Logged By], 
    NULL AS [Changed From], 
    NULL AS [Changed To],
    NULL AS [Assigned To],
    NULL AS [Date Changed],
    1 AS [RANK],
    ISNULL(TT.value2,'') + CONVERT(VARCHAR, TL.TicketID) AS [Rank2]

    FROM ticketStatus_log TL 
    LEFT JOIN Users U ON U.userID = TL.UserID
    LEFT JOIN Users US ON US.UserID = TL.AssignedTo
    LEFT JOIN Tickets T ON T.ticketID = TL.TicketID
    LEFT JOIN Lookup TT ON TT.LookupID = T.TicketType

    UNION ALL

    SELECT DISTINCT
    '' AS [Ticket No], 
    ISNULL(U.FirstName,'') + ' ' + ISNULL(U.Surname,'') AS [Logged By], 
    TL.tStatus AS [Changed From], 
    TL.CurrentStatus AS [Changed To],
    ISNULL(US.FirstName,'') + ' ' + ISNULL(US.Surname,'') AS [Assigned To],
    CONVERT(VARCHAR,TL.DATE, 113) AS [Date Changed], 
    2 AS RANK,
    ISNULL(TT.value2,'') + CONVERT(VARCHAR, TL.TicketID) AS [Rank2]

    FROM ticketStatus_log TL 
    LEFT JOIN Users U ON U.userID = TL.UserID
    LEFT JOIN Users US ON US.UserID = TL.AssignedTo
     LEFT JOIN Tickets T ON T.ticketID = TL.TicketID
    LEFT JOIN Lookup TT ON TT.LookupID = T.TicketType
    )K

    ORDER BY K.[Rank2], K.[RANK]
GO