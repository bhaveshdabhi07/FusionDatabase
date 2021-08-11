CREATE TABLE [dbo].[TicketAssignee] (
  [TicketAssigneeID] [int] IDENTITY,
  [TicketID] [int] NULL,
  [AssigneeID] [int] NULL,
  CONSTRAINT [PK_TicketAssignee] PRIMARY KEY CLUSTERED ([TicketAssigneeID])
)
ON [PRIMARY]
GO