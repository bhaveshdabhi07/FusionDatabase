CREATE TABLE [dbo].[AccEntityDiscountStock] (
  [EntityDiscountStockID] [bigint] IDENTITY,
  [EntityDiscountID] [bigint] NULL,
  [StockID] [int] NULL,
  CONSTRAINT [PK_AccEntityDiscountStock] PRIMARY KEY CLUSTERED ([EntityDiscountStockID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_AccEntityDiscountStock_EntityDiscountID]
  ON [dbo].[AccEntityDiscountStock] ([EntityDiscountID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccEntityDiscountStock_StockID]
  ON [dbo].[AccEntityDiscountStock] ([StockID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccEntityDiscountStock]
  ADD CONSTRAINT [FK_AccEntityDiscountStock_AccEntityDiscountStock_EntityDiscountID] FOREIGN KEY ([EntityDiscountID]) REFERENCES [dbo].[AccEntityDiscount] ([EntityDiscountID])
GO