CREATE TABLE [dbo].[TicketChatReply] (
  [ReplyID] [int] IDENTITY,
  [InProgress] [bit] NULL,
  [ReplyToID] [int] NULL,
  [ChatID] [int] NULL,
  [Comments] [nvarchar](4000) NULL,
  [CreatedByID] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [TicketID] [int] NULL,
  [Query] [bit] NULL,
  [Complete] [bit] NULL,
  [Confirmed] [bit] NULL,
  CONSTRAINT [PK_TicketChatReply] PRIMARY KEY CLUSTERED ([ReplyID])
)
ON [PRIMARY]
GO