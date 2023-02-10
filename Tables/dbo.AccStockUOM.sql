CREATE TABLE [dbo].[AccStockUOM] (
  [AccStockUOMID] [bigint] IDENTITY,
  [StockID] [bigint] NULL,
  [UnitID] [int] NULL,
  [Ratio] [decimal] NULL
)
ON [PRIMARY]
GO