CREATE TABLE [dbo].[ChatMessages] (
  [messageID] [int] IDENTITY,
  [mFrom] [varchar](50) NULL,
  [mTo] [varchar](50) NULL,
  [Message] [varchar](5000) NULL,
  [SentDate] [datetime] NOT NULL,
  [SentTime] [datetime] NULL,
  PRIMARY KEY CLUSTERED ([messageID])
)
ON [PRIMARY]
GO