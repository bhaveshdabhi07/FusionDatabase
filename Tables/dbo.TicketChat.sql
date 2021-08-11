CREATE TABLE [dbo].[TicketChat] (
  [ChatID] [int] IDENTITY,
  [InProgress] [bit] NULL,
  [IsReplied] [bit] NULL,
  [TicketID] [int] NULL,
  [CreatedByID] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [AssigneeID] [int] NULL,
  [Comments] [nvarchar](4000) NULL,
  [Query] [bit] NULL,
  [Complete] [bit] NULL,
  [Confirmed] [bit] NULL,
  CONSTRAINT [PK_TicketChat] PRIMARY KEY CLUSTERED ([ChatID])
)
ON [PRIMARY]
GO