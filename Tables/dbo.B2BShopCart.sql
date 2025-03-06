CREATE TABLE [dbo].[B2BShopCart] (
  [ItemID] [int] IDENTITY,
  [UserID] [int] NULL,
  [StockID] [bigint] NULL,
  [PriceCategoryID] [int] NULL,
  [ContainerID] [int] NULL,
  [Qty] [float] NULL,
  [Type] [int] NULL,
  [HumeEntityID] [int] NULL,
  [LineID] [int] NULL,
  [Price] [float] NULL,
  [PriceType] [varchar](100) NULL,
  [Tax] [decimal](18, 2) NULL,
  [SellingPriceX] [float] NULL,
  [Currency] [varchar](500) NULL,
  [MultiplierValue] [float] NULL,
  CONSTRAINT [PK_B2BShopCart] PRIMARY KEY CLUSTERED ([ItemID])
)
ON [PRIMARY]
GO