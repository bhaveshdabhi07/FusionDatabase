CREATE TABLE [dbo].[ProjectDashboardReplies] (
  [ReplyID] [int] IDENTITY,
  [Complete] [bit] NULL,
  [Confirmed] [bit] NULL,
  [InProgress] [bit] NULL,
  [ReplyToID] [int] NULL,
  [ChatID] [int] NOT NULL,
  [Comments] [varchar](8000) NULL,
  [CreatedByID] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [ProjectID] [int] NULL,
  [Query] [bit] NULL,
  CONSTRAINT [PK__ProjectD__C25E462956CA82C8] PRIMARY KEY CLUSTERED ([ReplyID])
)
ON [PRIMARY]
GO