CREATE TABLE [dbo].[AccStockUOM] (
  [AccStockUOMID] [bigint] IDENTITY,
  [StockID] [bigint] NULL,
  [UnitID] [int] NULL,
  [Ratio] [decimal] NULL,
  [Length] [float] NULL,
  [Width] [float] NULL,
  [Height] [float] NULL,
  [Volume] [float] NULL,
  [Weight] [float] NULL
)
ON [PRIMARY]
GO