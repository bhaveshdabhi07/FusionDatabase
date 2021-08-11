CREATE TABLE [dbo].[AccEntityDiscountPriceCategory] (
  [EntityDiscountPriceCategoryID] [bigint] IDENTITY,
  [EntityDiscountID] [bigint] NULL,
  [PriceCategoryID] [bigint] NULL,
  CONSTRAINT [PK_AccEntityDiscountPriceCategory] PRIMARY KEY CLUSTERED ([EntityDiscountPriceCategoryID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_AccEntityDiscountPriceCategory_EntityDiscountID]
  ON [dbo].[AccEntityDiscountPriceCategory] ([EntityDiscountID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccEntityDiscountPriceCategory_PriceCategoryID]
  ON [dbo].[AccEntityDiscountPriceCategory] ([PriceCategoryID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccEntityDiscountPriceCategory]
  ADD CONSTRAINT [FK_AccEntityDiscountPriceCategory_AccEntityDiscountPriceCategory_EntityDiscountID] FOREIGN KEY ([EntityDiscountID]) REFERENCES [dbo].[AccEntityDiscount] ([EntityDiscountID])
GO