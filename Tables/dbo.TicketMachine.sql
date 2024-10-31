CREATE TABLE [dbo].[TicketMachine] (
  [TicketMachineID] [int] IDENTITY,
  [TicketID] [int] NULL,
  [MachineID] [int] NULL,
  [isSelected] [bit] NULL,
  CONSTRAINT [PK_TicketMachine] PRIMARY KEY CLUSTERED ([TicketMachineID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_TicketMachine_ticketID]
  ON [dbo].[TicketMachine] ([TicketID])
  ON [PRIMARY]
GO