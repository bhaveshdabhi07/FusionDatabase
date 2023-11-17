CREATE TABLE [dbo].[AdvancedEventLog] (
  [EventID] [bigint] IDENTITY,
  [Message] [varchar](max) NULL,
  [InnerException] [varchar](max) NULL,
  [StackTrace] [varchar](max) NULL,
  [MethodName] [varchar](max) NULL,
  [LogDate] [datetime] NULL,
  [ProjectName] [varchar](1000) NULL,
  CONSTRAINT [PK__Advanced__7944C8705C3C82B4] PRIMARY KEY CLUSTERED ([EventID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO