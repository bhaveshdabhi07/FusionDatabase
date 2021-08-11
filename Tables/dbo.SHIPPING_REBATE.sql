CREATE TABLE [dbo].[SHIPPING_REBATE] (
  [ShippingRebateID] [bigint] IDENTITY,
  [ShippingManifestID] [bigint] NULL,
  [AssetID] [bigint] NULL,
  [AssetDetailID] [int] NULL,
  [StockTransferDocID] [bigint] NULL,
  [TotalRebateValue] [float] NULL,
  CONSTRAINT [PK_SHIPPING_REBATE] PRIMARY KEY CLUSTERED ([ShippingRebateID])
)
ON [PRIMARY]
GO