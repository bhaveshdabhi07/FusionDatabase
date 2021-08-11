CREATE TABLE [dbo].[AccStockTypePrefix] (
  [StockTypePrefixID] [int] IDENTITY,
  [StockTypeID] [int] NULL,
  [Prefix] [varchar](50) NULL,
  CONSTRAINT [PK_AccStockTypePrefix] PRIMARY KEY CLUSTERED ([StockTypePrefixID])
)
ON [PRIMARY]
GO