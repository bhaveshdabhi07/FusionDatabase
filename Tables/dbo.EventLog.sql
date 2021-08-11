CREATE TABLE [dbo].[EventLog] (
  [LogTime] [datetime] NULL,
  [Event] [varchar](100) NULL,
  [Descr] [varchar](max) NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO