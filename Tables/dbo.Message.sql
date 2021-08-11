CREATE TABLE [dbo].[Message] (
  [MessageID] [int] IDENTITY,
  [MessageTo] [varchar](4000) NULL,
  [MessageFrom] [varchar](50) NULL,
  [MessageSubject] [varchar](8000) NULL,
  [MessageBody] [varchar](1000) NULL,
  [IsBodyHTML] [bit] NULL,
  PRIMARY KEY CLUSTERED ([MessageID])
)
ON [PRIMARY]
GO