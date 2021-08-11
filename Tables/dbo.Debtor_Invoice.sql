CREATE TABLE [dbo].[Debtor_Invoice] (
  [InvoiceID] [int] IDENTITY NOT FOR REPLICATION,
  [SrcUid] [uniqueidentifier] NULL,
  [EntityID] [int] NULL,
  [AccountCustomerID] [varchar](10) NULL,
  [AccountDescription] [varchar](200) NULL,
  [InvoiceNum] [varchar](10) NULL,
  [InvoiceDate] [datetime] NULL,
  [SPersonID] [varchar](50) NULL,
  [Warehouse] [varchar](50) NULL,
  [JournalNum] [int] NULL,
  [JournalEntry] [int] NULL,
  [InvoiceValue] [decimal] NULL,
  [Currency] [char](3) NULL,
  CONSTRAINT [PK_Debtor_Invoice] PRIMARY KEY CLUSTERED ([InvoiceID])
)
ON [PRIMARY]
GO