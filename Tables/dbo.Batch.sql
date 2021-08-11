CREATE TABLE [dbo].[Batch] (
  [BatchID] [int] IDENTITY,
  [ContactSourceInfoID] [int] NULL,
  [UseMailMerging] [bit] NULL,
  [BatchName] [varchar](50) NULL,
  [BatchClient1ID] [int] NULL,
  [BatchClient2ID] [int] NULL,
  [BatchMessageID] [int] NULL,
  [BatchRecipsPerMessage] [int] NULL,
  [SuspendOnQuotaReached] [bit] NULL,
  [CancelOnQuotaReached] [bit] NULL,
  [UseSecondaryClient] [bit] NULL,
  PRIMARY KEY CLUSTERED ([BatchID])
)
ON [PRIMARY]
GO