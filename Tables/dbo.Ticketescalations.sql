CREATE TABLE [dbo].[Ticketescalations] (
  [TicketIDs] [int] IDENTITY,
  [Severenity] [varchar](50) NULL,
  [TimeEsc] [int] NOT NULL,
  [stafflist] [varchar](50) NULL,
  [Severenityid] [int] NOT NULL,
  PRIMARY KEY CLUSTERED ([TicketIDs])
)
ON [PRIMARY]
GO