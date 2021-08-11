CREATE TABLE [dbo].[TopN] (
  [UserID] [varchar](50) NOT NULL,
  [Company] [varchar](50) NOT NULL,
  [Rank] [int] NOT NULL,
  [DocNo] [int] NULL,
  [IndNo] [int] NULL,
  [DateAccessed] [datetime] NULL,
  [LogType] [varchar](20) NOT NULL CONSTRAINT [DF_TopN_LogType] DEFAULT (''),
  CONSTRAINT [PK_TopN] PRIMARY KEY CLUSTERED ([UserID], [Company], [Rank])
)
ON [PRIMARY]
GO