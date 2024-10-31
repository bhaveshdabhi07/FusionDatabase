CREATE TABLE [dbo].[TicketContacts] (
  [TicketContID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityContactID] [int] NULL,
  [TicketID] [int] NULL,
  [IsHolding] [bit] NULL,
  CONSTRAINT [PK_TicketContacts] PRIMARY KEY CLUSTERED ([TicketContID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_TicketContact_TicketID]
  ON [dbo].[TicketContacts] ([TicketID])
  ON [PRIMARY]
GO