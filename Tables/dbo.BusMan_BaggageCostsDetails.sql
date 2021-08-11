CREATE TABLE [dbo].[BusMan_BaggageCostsDetails] (
  [BaggageDetailsID] [int] IDENTITY,
  [BaggageCostID] [int] NULL,
  [StockID] [bigint] NULL,
  [StockQTY] [float] NULL,
  [StockPrice] [float] NULL,
  [Tax] [float] NULL,
  [TaxTypeID] [int] NULL,
  [PriceCategoryID] [int] NULL,
  [IsLoaded] [bit] NULL,
  [IsOffLoaded] [bit] NULL,
  CONSTRAINT [PK_BusMan_BaggageCostsDetails] PRIMARY KEY CLUSTERED ([BaggageDetailsID])
)
ON [PRIMARY]
GO