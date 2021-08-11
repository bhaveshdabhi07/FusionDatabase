CREATE TABLE [dbo].[Deal_CostDetails] (
  [LineID] [bigint] IDENTITY,
  [StockID] [bigint] NULL,
  [StockCode] [varchar](255) NULL,
  [StockDescription] [varchar](8000) NULL,
  [Qty] [float] NULL,
  [PriceCategoryID] [int] NULL,
  [CostPriceEx] [float] NULL,
  [PriceEx] [float] NULL,
  [DiscPerc] [float] NULL,
  [TaxTypeID] [int] NULL,
  [Tax] [float] NULL,
  [Comments] [nvarchar](max) NULL,
  [ContainerID] [int] NULL,
  [StockTypeID] [int] NULL,
  [StockSubTypeID] [int] NULL,
  [DealID] [int] NULL,
  [CostProbabilityID] [int] NULL,
  CONSTRAINT [PK_Deal_CostDetails] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO