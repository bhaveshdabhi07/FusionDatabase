CREATE TABLE [dbo].[log] (
  [logId] [bigint] IDENTITY,
  [Exception] [varchar](8000) NULL,
  [StackTrace] [varchar](8000) NULL,
  [InnerException] [varchar](8000) NULL,
  [LogDate] [datetime] NOT NULL,
  [IsSent] [bit] NULL,
  [LoggedBy] [varchar](4000) NOT NULL,
  [EmailType] [int] NULL,
  [EmailSentLogID] [bigint] NULL,
  CONSTRAINT [PK_log] PRIMARY KEY CLUSTERED ([logId])
)
ON [PRIMARY]
GO