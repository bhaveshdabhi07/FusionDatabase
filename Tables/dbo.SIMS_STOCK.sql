CREATE TABLE [dbo].[SIMS_STOCK] (
  [SIMSStockID] [int] IDENTITY,
  [SERIAL_NUMBER] [varchar](1000) NULL,
  [SimNo] [varchar](1000) NULL,
  [SimKitBoxNo] [varchar](1000) NULL,
  [SimKitBrickNo] [varchar](1000) NULL,
  [EntityID] [int] NULL,
  [NetworkProvider] [varchar](max) NULL,
  [StockAllocated] [bit] NULL,
  [SubDealerID] [int] NULL,
  [Date] [datetime] NULL,
  CONSTRAINT [PK_SIMS_STOCK] PRIMARY KEY CLUSTERED ([SIMSStockID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO