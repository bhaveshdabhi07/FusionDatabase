CREATE TABLE [dbo].[EntityStockCode] (
  [EntityStockCodeID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [StockID] [int] NULL,
  [EntityStockCode] [varchar](50) NULL,
  [EntityStockDescription] [varchar](8000) NULL,
  CONSTRAINT [PK_EntityStockCode] PRIMARY KEY CLUSTERED ([EntityStockCodeID])
)
ON [PRIMARY]
GO