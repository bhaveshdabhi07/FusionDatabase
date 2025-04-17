CREATE TABLE [dbo].[AccStockGroupType] (
  [StockGroupTypeID] [bigint] IDENTITY,
  [Description] [nvarchar](200) NULL,
  [Weight] [int] NULL,
  [Heigth] [int] NULL,
  [Width] [int] NULL,
  [Length] [int] NULL,
  [CostPrice] [float] NULL,
  CONSTRAINT [PK_AccStockGroupType] PRIMARY KEY CLUSTERED ([StockGroupTypeID])
)
ON [PRIMARY]
GO