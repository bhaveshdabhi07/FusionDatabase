CREATE TABLE [dbo].[BatchItem] (
  [BatchItemID] [int] IDENTITY,
  [BatchID] [int] NULL,
  [MessageID] [int] NULL,
  [SMTPClient1ID] [int] NULL,
  [SMTPClient2ID] [int] NULL,
  [ContactID] [int] NULL,
  [IsSent] [bit] NULL,
  [IsSuccess] [bit] NULL,
  PRIMARY KEY CLUSTERED ([BatchItemID])
)
ON [PRIMARY]
GO