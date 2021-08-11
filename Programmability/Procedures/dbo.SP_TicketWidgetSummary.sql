SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_TicketWidgetSummary]
as

--Created By : Freddy Schlechter
--Created Date : 2020/06/22
--Modified By : Freddy
--Modified Date : 06/05/2021

Select
'New Tickets Today' as [name],
Convert(decimal(18,2),Count(*)) as [y]
From Tickets T
Where CAST(T.DateCaptured as date) = CAST(GETDATE() as date)

UNION ALL

Select
'Tickets Completed Today' as [name],
Convert(decimal(18,2),Count(*)) as [y]
From Tickets T
Left Join Lookup L
ON T.tStatus = L.LookupID
--Left Join (Select * From ticketStatus_log Where CurrentStatus LIKE '%Complete%') TS
--ON T.TicketID = TS.TicketID
Where CAST(T.DateCompleted as date) = CAST(GetDATE() as date) 


UNION ALL

Select
'New Tickets this Month' as [name],
Convert(decimal(18,2),Count(*)) as [y]
From Tickets T
Where DatePART(MONTH,DateCaptured) = DATEPART(MONTH,GETDATE()) AND DATEPART(YEAR,DateCaptured) = DATEPART(YEAR,GetDATE())

UNION ALL

Select
'Completed Tickets this Month' as [name],
Convert(decimal(18,2),Count(*)) as [y]
From Tickets T
Left Join Lookup L
ON T.tStatus = L.LookupID
--Left Join (Select * From ticketStatus_log Where CurrentStatus LIKE '%Complete%') TS
--ON T.TicketID = TS.TicketID
Where DatePART(MONTH,T.DateCompleted) = DATEPART(MONTH,GETDATE()) AND DATEPART(YEAR,T.DateCompleted) = DATEPART(YEAR,GetDATE())
GO