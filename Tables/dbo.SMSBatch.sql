CREATE TABLE [dbo].[SMSBatch] (
  [SMSBatchID] [int] IDENTITY,
  [EntityContactID] [int] NULL,
  [DateAdded] [datetime] NULL,
  CONSTRAINT [PK_SMSBatch] PRIMARY KEY CLUSTERED ([SMSBatchID])
)
ON [PRIMARY]
GO