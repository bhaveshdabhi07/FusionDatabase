CREATE TABLE [dbo].[TicketEmailMap] (
  [TicketMapID] [bigint] IDENTITY,
  [ticketID] [bigint] NULL,
  [EmailID] [varchar](max) NULL,
  [DateRecieved] [datetime] NULL,
  [ReplySent] [bit] NULL,
  [FromSniffer] [varchar](100) NULL,
  CONSTRAINT [TicketEmailMap_pk] PRIMARY KEY CLUSTERED ([TicketMapID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO