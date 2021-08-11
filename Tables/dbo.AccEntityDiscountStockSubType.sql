CREATE TABLE [dbo].[AccEntityDiscountStockSubType] (
  [EntityDiscountStockSubTypeID] [bigint] IDENTITY,
  [EntityDiscountID] [bigint] NULL,
  [StockSubTypeID] [int] NULL,
  CONSTRAINT [PK_AccEntityDiscountStockSubType] PRIMARY KEY CLUSTERED ([EntityDiscountStockSubTypeID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_AccEntityDiscountStockSubType_EntityDiscountID]
  ON [dbo].[AccEntityDiscountStockSubType] ([EntityDiscountID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccEntityDiscountStockSubType_StockSubTypeID]
  ON [dbo].[AccEntityDiscountStockSubType] ([StockSubTypeID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccEntityDiscountStockSubType]
  ADD CONSTRAINT [FK_AccEntityDiscountStockSubType_AccEntityDiscountStockSubType_EntityDiscountID] FOREIGN KEY ([EntityDiscountID]) REFERENCES [dbo].[AccEntityDiscount] ([EntityDiscountID])
GO