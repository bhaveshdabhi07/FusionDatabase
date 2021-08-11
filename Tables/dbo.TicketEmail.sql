CREATE TABLE [dbo].[TicketEmail] (
  [TicketStatusID] [int] IDENTITY,
  [StatusID] [int] NULL,
  [EmailTicket] [varchar](50) NULL,
  CONSTRAINT [PK_TicketEmail] PRIMARY KEY CLUSTERED ([TicketStatusID])
)
ON [PRIMARY]
GO