CREATE TABLE [dbo].[EmailSendTo] (
  [DocID] [bigint] IDENTITY,
  [FromEntityID] [bigint] NULL,
  [SendToEntityID] [bigint] NULL,
  PRIMARY KEY CLUSTERED ([DocID])
)
ON [PRIMARY]
GO