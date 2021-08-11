CREATE TABLE [dbo].[_SIMS_STOCK] (
  [SIMSStockID] [int] IDENTITY,
  [SimNo] [varchar](1000) NULL,
  [SimKitBoxNo] [varchar](1000) NULL,
  [SimKitBrickNo] [varchar](1000) NULL,
  [EntityID] [int] NULL,
  [NetworkProvider] [varchar](max) NULL,
  [StockAllocated] [bit] NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO