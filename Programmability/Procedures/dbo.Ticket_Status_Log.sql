SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create procedure [dbo].[Ticket_Status_Log]
@ticketID INT = NULL

AS
BEGIN

SELECT
    TL.ID,
    ISNULL(U.FirstName,'') + ' ' + ISNULL(U.Surname,'') AS [LoggedBy],
    TL.tStatus AS [ChangedFrom],
    TL.CurrentStatus AS [ChangedTo],
    ISNULL(US.FirstName,'') + ' ' + ISNULL(US.Surname,'') AS [AssignedTo],
    CONVERT(VARCHAR,TL.DATE, 113) AS [DateChanged],
    ISNULL(TL.DaysInStatus, (SELECT DATEDIFF(Day, (SELECT MAX(Date) FROM TicketStatus_Log WHERE TicketID = @ticketID),
    GETDATE()))) AS [DaysInStatus],
    CASE
      WHEN ISNULL(SendSMS, 0) = 0 THEN 'No'
    ELSE 'Yes'
      END AS [SendSMS],
    CASE
      WHEN ISNULL(EmailClient, 0) = 0 THEN 'No'
    ELSE 'Yes'
      END AS [EmailClient],
    CASE
      WHEN ISNULL(EmailSalesRep, 0) = 0 THEN 'No'
    ELSE 'Yes'
      END AS [EmailSalesRep],
    CASE
      WHEN ISNULL(EmailAssignee, 0) = 0 THEN 'No'
    ELSE 'Yes'
      END AS [EmailAssignee]
    FROM ticketStatus_log TL
    LEFT JOIN Users U ON U.userID = TL.UserID
    LEFT JOIN Users US ON US.UserID = TL.AssignedTo
    WHERE TL.TicketID = @ticketID
    ORDER BY TL.Date DESC

END
GO