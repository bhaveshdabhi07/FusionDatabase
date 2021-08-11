CREATE TABLE [dbo].[MailBatch] (
  [MailBatchID] [int] IDENTITY NOT FOR REPLICATION,
  [DateAdded] [smalldatetime] NULL,
  [Email] [varchar](50) NULL,
  [IsSent] [bit] NULL,
  [IsSuccess] [bit] NULL,
  CONSTRAINT [PK_MailBatch] PRIMARY KEY CLUSTERED ([MailBatchID])
)
ON [PRIMARY]
GO