CREATE TABLE [dbo].[TicketStatusEmailUsers] (
  [TicketStatusEmailUsersID] [int] IDENTITY,
  [TicketStatusID] [int] NULL,
  [StaffID] [int] NULL,
  CONSTRAINT [PK_TicketStatusEmailUsers] PRIMARY KEY CLUSTERED ([TicketStatusEmailUsersID])
)
ON [PRIMARY]
GO