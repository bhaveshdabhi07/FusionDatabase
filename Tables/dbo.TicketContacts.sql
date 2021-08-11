CREATE TABLE [dbo].[TicketContacts] (
  [TicketContID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityContactID] [int] NULL,
  [TicketID] [int] NULL,
  [IsHolding] [bit] NULL,
  CONSTRAINT [PK_TicketContacts] PRIMARY KEY CLUSTERED ([TicketContID])
)
ON [PRIMARY]
GO