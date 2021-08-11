CREATE TABLE [dbo].[AccountClaims] (
  [SalesOrder] [char](10) NULL,
  [SrcUid] [uniqueidentifier] NULL,
  [CustomerName] [varchar](50) NULL,
  [LineType] [char](1) NULL,
  [StockCode] [char](30) NULL,
  [Warehouse] [char](5) NULL,
  [OrderDate] [datetime] NULL,
  [OrderQty] [decimal] NULL,
  [Uom] [char](3) NULL,
  [Price] [decimal] NULL,
  [Comment] [char](45) NULL
)
ON [PRIMARY]
GO