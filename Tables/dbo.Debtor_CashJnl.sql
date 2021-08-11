CREATE TABLE [dbo].[Debtor_CashJnl] (
  [JournalID] [int] IDENTITY,
  [SrcUid] [uniqueidentifier] NULL,
  [Journal] [int] NULL,
  [EntryNumber] [int] NULL,
  [SubEntry] [int] NULL,
  [GrossPayment] [int] NULL,
  [InvoiceNum] [varchar](10) NULL,
  PRIMARY KEY CLUSTERED ([JournalID])
)
ON [PRIMARY]
GO