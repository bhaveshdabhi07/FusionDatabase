CREATE TABLE [dbo].[AccSTOCK_ByProduct] (
  [ByProductID] [int] IDENTITY,
  [PriStockID] [int] NULL,
  [DepStockID] [int] NULL,
  [DepByProductQty] [float] NULL,
  [DeductFromLandedCost] [bit] NULL,
  [PriceCategoryID] [int] NULL,
  CONSTRAINT [PK_AccSTOCK_ByProduct] PRIMARY KEY CLUSTERED ([ByProductID])
)
ON [PRIMARY]
GO