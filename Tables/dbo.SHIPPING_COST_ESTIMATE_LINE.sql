CREATE TABLE [dbo].[SHIPPING_COST_ESTIMATE_LINE] (
  [ShippingCostEstimateLineID] [bigint] IDENTITY,
  [ShippingManifestID] [bigint] NULL,
  [StockID] [bigint] NULL,
  [IncludeInLandedCost] [bit] NULL,
  [CalculatedOn] [varchar](50) NULL,
  [Currency] [varchar](50) NULL,
  [ROE] [float] NULL,
  [UnitRate] [float] NULL,
  [TotalEstimatedCost] [float] NULL,
  [SupplierID] [int] NULL,
  CONSTRAINT [PK_SHIPPING_COST_ESTIMATE_LINE] PRIMARY KEY CLUSTERED ([ShippingCostEstimateLineID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_SHIPPING_COST_ESTIMATE_LINE_StockID]
  ON [dbo].[SHIPPING_COST_ESTIMATE_LINE] ([StockID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[SHIPPING_COST_ESTIMATE_LINE]
  ADD CONSTRAINT [FK_SHIPPING_COST_ESTIMATE_LINE_SHIPPING_MANIFEST] FOREIGN KEY ([ShippingManifestID]) REFERENCES [dbo].[SHIPPING_MANIFEST] ([ShippingManifestID])
GO