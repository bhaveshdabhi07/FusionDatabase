CREATE TABLE [dbo].[AccStockSubTypePrefix] (
  [StockSubTypePrefixID] [int] IDENTITY,
  [StockSubTypeID] [int] NULL,
  [Prefix] [varchar](50) NULL,
  CONSTRAINT [PK_AccStockSubTypePrefix] PRIMARY KEY CLUSTERED ([StockSubTypePrefixID])
)
ON [PRIMARY]
GO