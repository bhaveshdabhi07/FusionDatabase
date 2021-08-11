CREATE TABLE [dbo].[PO_Invoice] (
  [InvoiceID] [int] IDENTITY,
  [OrigDiscValue] [decimal] NULL,
  [Currency] [varchar](3) NULL,
  [DueDate] [datetime] NULL,
  [JournalNum] [varchar](10) NULL,
  [JournalEntry] [varchar](10) NULL,
  [SrcUid] [uniqueidentifier] NULL,
  [Supplier] [varchar](50) NULL,
  [AccountNum] [varchar](10) NULL,
  [InvoiceNum] [varchar](20) NULL,
  [InvoiceDate] [datetime] NULL,
  [PaymGrossValue] [decimal] NULL,
  [PaymDiscValue] [decimal] NULL,
  [OrigInvValue] [decimal] NULL,
  PRIMARY KEY CLUSTERED ([InvoiceID])
)
ON [PRIMARY]
GO