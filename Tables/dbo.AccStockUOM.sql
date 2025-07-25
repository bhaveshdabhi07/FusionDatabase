CREATE TABLE [dbo].[AccStockUOM] (
  [AccStockUOMID] [bigint] IDENTITY,
  [StockID] [bigint] NULL,
  [UnitID] [int] NULL,
  [Ratio] [decimal] NULL,
  [Length] [float] NULL,
  [Width] [float] NULL,
  [Height] [float] NULL,
  [Volume] [float] NULL,
  [Weight] [float] NULL,
  [UOMbarcode] [varchar](50) NULL
  CONSTRAINT [PK_AccStockUOMID] PRIMARY KEY CLUSTERED ([AccStockUOMID])
)
ON [PRIMARY]
GO