CREATE TABLE [dbo].[ResourceProductBy] (
  [ResourceProductByID] [int] IDENTITY,
  [ResourceID] [int] NULL,
  [StockID] [int] NULL,
  [TotalVolume] [float] NULL,
  [PriceCategoryID] [int] NULL,
  [TotalWeight] [float] NULL,
  [UnitAmount] [float] NULL,
  [MaterialCost] [float] NULL,
  CONSTRAINT [PK_ResourceProductBy] PRIMARY KEY CLUSTERED ([ResourceProductByID])
)
ON [PRIMARY]
GO