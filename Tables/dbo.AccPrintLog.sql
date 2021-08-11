CREATE TABLE [dbo].[AccPrintLog] (
  [AccPrintLogID] [bigint] IDENTITY,
  [LogDate] [datetime] NULL,
  [DocID] [bigint] NULL,
  [DebtorOrCreditor] [varchar](1) NULL,
  [PrintDate] [datetime] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_AccPrintLog] PRIMARY KEY CLUSTERED ([AccPrintLogID])
)
ON [PRIMARY]
GO