CREATE TABLE [dbo].[AccEntityDiscountStockType] (
  [EntityDiscountStockTypeID] [bigint] IDENTITY,
  [EntityDiscountID] [bigint] NULL,
  [StockTypeID] [int] NULL,
  CONSTRAINT [PK_AccEntityDiscountStockType] PRIMARY KEY CLUSTERED ([EntityDiscountStockTypeID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_AccEntityDiscountStockType_EntityDiscountID]
  ON [dbo].[AccEntityDiscountStockType] ([EntityDiscountID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccEntityDiscountStockType_StockTypeID]
  ON [dbo].[AccEntityDiscountStockType] ([StockTypeID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccEntityDiscountStockType]
  ADD CONSTRAINT [FK_AccEntityDiscountStockType_AccEntityDiscountStockType_EntityDiscountID] FOREIGN KEY ([EntityDiscountID]) REFERENCES [dbo].[AccEntityDiscount] ([EntityDiscountID])
GO