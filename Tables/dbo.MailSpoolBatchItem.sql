CREATE TABLE [dbo].[MailSpoolBatchItem] (
  [MailSpoolBatchItemID] [int] IDENTITY,
  [MailSpoolBatchID] [int] NULL,
  [Email] [varchar](200) NULL,
  [IsSent] [bit] NULL,
  [IsSuccess] [bit] NULL,
  PRIMARY KEY CLUSTERED ([MailSpoolBatchItemID])
)
ON [PRIMARY]
GO