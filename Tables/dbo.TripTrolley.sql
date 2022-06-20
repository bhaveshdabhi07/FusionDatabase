CREATE TABLE [dbo].[TripTrolley] (
  [TrolleyID] [bigint] IDENTITY,
  [StockID] [bigint] NULL,
  [StockCode] [varchar](500) NULL,
  [StockDescription] [varchar](8000) NULL,
  [Qty] [float] NULL,
  [Comments] [varchar](8000) NULL,
  [PriceCategoryID] [int] NULL,
  [ContainerID] [int] NULL,
  [TripID] [int] NULL,
  CONSTRAINT [PK_TripTrolley] PRIMARY KEY CLUSTERED ([TrolleyID])
)
ON [PRIMARY]
GO