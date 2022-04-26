CREATE TABLE [dbo].[AccStats] (
  [AccStatID] [int] IDENTITY,
  [AccStatCodeID] [int] NULL,
  [AccStatBatchID] [int] NULL,
  [Value] [decimal](18, 2) NULL,
  CONSTRAINT [PK_AccStats] PRIMARY KEY CLUSTERED ([AccStatID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccStats]
  ADD CONSTRAINT [FK_AccStats_AccStatCode] FOREIGN KEY ([AccStatBatchID]) REFERENCES [dbo].[AccStatBatch] ([AccStatBatchID])
GO

ALTER TABLE [dbo].[AccStats]
  ADD CONSTRAINT [FK_AccStats_AccStatCode1] FOREIGN KEY ([AccStatCodeID]) REFERENCES [dbo].[AccStatCode] ([AccStatCodeID])
GO