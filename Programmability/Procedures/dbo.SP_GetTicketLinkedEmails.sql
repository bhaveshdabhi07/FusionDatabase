SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_GetTicketLinkedEmails](@TicketID as INT)
AS
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
--Created By   : Dylan Auton
--Created Date : 2020/03/20 11:47
--Last modified by  :     Bhavesh Dabhi
--Last modified     :     2020/05/11
--Comments		  :		Added the email sent log for tickets
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
--DECLARE @TicketID AS INT = 1374

SELECT
ED.EntityDocumentID as ID,
	'Email Sniffer' as SourceType,
    Description, 
    ED.DateLinked as [DateLinked],
    Path,
    Name
FROM EntityDocument ED
LEFT JOIN Lookup L
    ON L.LookupID = ED.DocTypeID
WHERE TicketID = @ticketID
    AND L.Class = 'documenttype' 
    AND (L.Value = 'Sniffer Email' OR L.Value = 'Sniffer Reply Email' OR LOWER(ISNULL(ED.Description,'')) = 'email attachment' OR LOWER(ISNULL(ED.Description,'')) = 'email sniffer')

UNION ALL

SELECT 
CAST(EmailSentLogID as int) as ID,
'System Generated' as SourceType,
EmailSubject,
DateSent as [DateLinked],
'' as Path,
EmailFrom
FROM EmailSentLog
where ModuleName = 'Ticket' AND DocID = @ticketID
GO