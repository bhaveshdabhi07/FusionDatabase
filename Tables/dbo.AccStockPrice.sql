CREATE TABLE [dbo].[AccStockPrice] (
  [StockPriceId] [bigint] IDENTITY,
  [StockId] [bigint] NULL,
  [DivisionId] [bigint] NULL,
  [CostPriceEx] [float] NULL,
  [SellingPriceEx] [float] NULL,
  [MinSellingPriceEx] [float] NULL,
  [CostPriceExBuffer] [float] NULL,
  [RentalPriceEx] [float] NULL,
  [IsMarginBased] [bit] NULL,
  [Markup] [float] NULL,
  [IsForExDependant] [bit] NULL,
  [ExchangeRateID] [int] NULL,
  [ForExMultiplier] [float] NULL,
  [ForexBasePrice] [float] NULL,
  [ConvertExchangeRateID] [int] NULL,
  [ForexDepTotal] [float] NULL,
  [PriceFromDocTotals] [bit] NULL,
  [CalcPriceUsing] [int] NULL,
  [CalcPriceUsingPerc] [float] NULL,
  [UseLandedCost] [bit] NULL,
  [LastUpdated] [datetime] NULL,
  [PriceCategoryID] [int] NULL,
  [ValidFrom] [datetime] NULL,
  [ValidTo] [datetime] NULL,
  [SupplierID] [int] NULL,
  [IsContract] [bit] NULL,
  [EntityID] [int] NULL,
  [SupplierStockCode] [varchar](1000) NULL,
  [WastePerc] [float] NULL,
  [NeverExpire] [bit] NULL,
  [CostLinkedToStockPriceId] [bigint] NULL,
  [UseCostPlusMethod] [bit] NULL,
  [NoDiscountAllowed] [bit] NULL,
  [KeepSellingPrice] [bit] NULL,
  CONSTRAINT [PK_AccStockPrice_1] PRIMARY KEY CLUSTERED ([StockPriceId])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockPrice_DivisionId]
  ON [dbo].[AccStockPrice] ([DivisionId])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockPrice_EntityID]
  ON [dbo].[AccStockPrice] ([EntityID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockPrice_ExchangeRateID]
  ON [dbo].[AccStockPrice] ([ExchangeRateID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockPrice_PriceCategoryID]
  ON [dbo].[AccStockPrice] ([PriceCategoryID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockPrice_StockId]
  ON [dbo].[AccStockPrice] ([StockId])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockPrice_SupplierID]
  ON [dbo].[AccStockPrice] ([SupplierID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockPrice_ValidFromTo]
  ON [dbo].[AccStockPrice] ([ValidFrom])
  ON [PRIMARY]
GO