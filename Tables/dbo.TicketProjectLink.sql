CREATE TABLE [dbo].[TicketProjectLink] (
  [ID] [int] IDENTITY,
  [TicketID] [int] NOT NULL,
  [ProjectID] [int] NOT NULL,
  CONSTRAINT [PK_TicketProjectLink] PRIMARY KEY CLUSTERED ([TicketID], [ProjectID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_TicketProjectLink_ProjectID]
  ON [dbo].[TicketProjectLink] ([ProjectID], [TicketID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[TicketProjectLink]
  ADD CONSTRAINT [FK_TicketProjectLink_Projects] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO

ALTER TABLE [dbo].[TicketProjectLink]
  ADD CONSTRAINT [FK_TicketProjectLink_Tickets] FOREIGN KEY ([TicketID]) REFERENCES [dbo].[Tickets] ([ticketID])
GO