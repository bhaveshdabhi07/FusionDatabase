CREATE TABLE [dbo].[TicketTransaction] (
  [TicketTransID] [int] IDENTITY,
  [TicketID] [int] NOT NULL,
  [Status] [varchar](50) NOT NULL,
  [Type] [varchar](150) NULL
)
ON [PRIMARY]
GO