CREATE TABLE [dbo].[ResourceComponent] (
  [ResourceComponentID] [int] IDENTITY,
  [ResourceID] [int] NULL,
  [StockID] [int] NULL,
  [PriceCategoryID] [int] NULL,
  [TotalVolumne] [float] NULL,
  [OverageMultiplier] [float] NULL,
  [TotalWeight] [float] NULL,
  [UnitUsedAmount] [float] NULL,
  [AfterWasteQTY] [float] NULL,
  [StrengthPerc] [float] NULL,
  [LandedCost] [float] NULL,
  [ExpectedWastePerc] [float] NULL,
  [MaterialCost] [float] NULL,
  CONSTRAINT [PK_ResourceComponent] PRIMARY KEY CLUSTERED ([ResourceComponentID])
)
ON [PRIMARY]
GO