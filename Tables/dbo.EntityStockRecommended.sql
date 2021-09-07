CREATE TABLE [dbo].[EntityStockRecommended] (
  [EntityStockRecommendID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [StockID] [bigint] NULL,
  [ContainerID] [bigint] NULL,
  [TypeID] [int] NULL,
  [SubTypeID] [int] NULL,
  [Qty] [float] NULL,
  CONSTRAINT [PK_EntityStockRecommended] PRIMARY KEY CLUSTERED ([EntityStockRecommendID])
)
ON [PRIMARY]
GO