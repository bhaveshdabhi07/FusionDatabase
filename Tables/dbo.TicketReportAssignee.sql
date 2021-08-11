CREATE TABLE [dbo].[TicketReportAssignee] (
  [TicketReportAssigneeID] [int] IDENTITY,
  [TicketID] [int] NULL,
  [AssigneeID] [int] NULL,
  CONSTRAINT [PK_TicketReportAssignee] PRIMARY KEY CLUSTERED ([TicketReportAssigneeID])
)
ON [PRIMARY]
GO