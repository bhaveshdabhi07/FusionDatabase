CREATE TABLE [dbo].[EmailSentLog] (
  [EmailSentLogID] [bigint] IDENTITY,
  [EmailTo] [varchar](max) NULL,
  [EmailSubject] [varchar](500) NULL,
  [EmailBody] [varchar](max) NULL,
  [IsSent] [bit] NOT NULL,
  [DateSent] [datetime] NULL,
  [SentByUserID] [int] NULL,
  [EntityID] [int] NULL,
  [EmailCC] [varchar](max) NULL,
  [EmailType] [int] NULL,
  [PageID] [int] NULL,
  [EmailFrom] [varchar](500) NULL,
  [ModuleName] [varchar](500) NULL,
  [DocID] [int] NULL,
  CONSTRAINT [PK_EmailSentLog] PRIMARY KEY CLUSTERED ([EmailSentLogID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO