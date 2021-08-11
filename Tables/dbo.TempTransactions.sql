CREATE TABLE [dbo].[TempTransactions] (
  [AccNo] [varchar](250) NULL,
  [CreatedBy] [int] NULL,
  [Company] [varchar](500) NULL,
  [VendorNo] [nvarchar](500) NULL,
  [Amount] [float] NULL,
  [Qty] [int] NULL,
  [Product] [varchar](500) NULL,
  [TransactionDate] [datetime] NULL,
  [DivisionID] [int] NULL,
  [SalesRepID] [int] NULL,
  [ID] [int] IDENTITY,
  [Memo] [varchar](500) NULL,
  [RegDate] [datetime] NULL,
  [Rep] [varchar](50) NULL
)
ON [PRIMARY]
GO