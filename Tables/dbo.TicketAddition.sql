CREATE TABLE [dbo].[TicketAddition] (
  [TicketAdditionID] [int] IDENTITY,
  [LookupID] [int] NULL,
  [TicketID] [int] NULL,
  CONSTRAINT [PK_TicketAddition] PRIMARY KEY CLUSTERED ([TicketAdditionID])
)
ON [PRIMARY]
GO