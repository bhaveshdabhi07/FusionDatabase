CREATE TABLE [dbo].[AccEmailLog] (
  [AccEmailLogID] [bigint] IDENTITY NOT FOR REPLICATION,
  [LogDate] [datetime] NULL,
  [DocID] [bigint] NULL,
  [DebtorOrCreditor] [varchar](200) NULL,
  [SentDate] [datetime] NULL,
  [UserID] [int] NULL,
  [AttachmentCount] [int] NULL,
  [EmailSize] [float] NULL,
  [Email] [varchar](255) NULL,
  [StaffID] [bigint] NULL
)
ON [PRIMARY]
GO