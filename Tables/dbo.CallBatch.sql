CREATE TABLE [dbo].[CallBatch] (
  [CallBatchID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityContactID] [int] NULL,
  [Completed] [bit] NULL,
  CONSTRAINT [PK_CallBatch] PRIMARY KEY CLUSTERED ([CallBatchID])
)
ON [PRIMARY]
GO