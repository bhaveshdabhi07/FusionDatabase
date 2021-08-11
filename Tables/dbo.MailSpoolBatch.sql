CREATE TABLE [dbo].[MailSpoolBatch] (
  [MailSpoolBatchID] [int] IDENTITY,
  [MaxRecipsPerMail] [int] NULL,
  [SMTPTimeout] [int] NULL,
  [WaitRetrySecs] [int] NULL,
  [MaxSequentialFails] [int] NULL,
  [IsComplete] [bit] NULL,
  [Subject] [varchar](200) NULL,
  [Sender] [varchar](200) NULL,
  [SMTPServer] [varchar](200) NULL,
  [SMTPPort] [int] NULL,
  [SMTPUsername] [varchar](50) NULL,
  [SMTPPassword] [varchar](50) NULL,
  [HTMLFilePath] [varchar](200) NULL,
  [AttachmentList] [varchar](1000) NULL,
  PRIMARY KEY CLUSTERED ([MailSpoolBatchID])
)
ON [PRIMARY]
GO