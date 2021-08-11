CREATE TABLE [dbo].[Ticketescalations] (
  [TicketIDs] [int] IDENTITY,
  [Severenity] [varchar](50) NOT NULL,
  [TimeEsc] [int] NOT NULL,
  [stafflist] [varchar](50) NOT NULL,
  [Severenityid] [int] NOT NULL,
  PRIMARY KEY CLUSTERED ([TicketIDs])
)
ON [PRIMARY]
GO