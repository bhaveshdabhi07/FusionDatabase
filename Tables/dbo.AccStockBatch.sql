CREATE TABLE [dbo].[AccStockBatch] (
  [StockBatchID] [bigint] IDENTITY,
  [StockID] [bigint] NULL,
  [BatchNumber] [varchar](255) NULL,
  [ManufacturedDate] [datetime] NULL,
  [BestBeforeDate] [datetime] NULL,
  [ExpiryDate] [datetime] NULL,
  [DateCreated] [datetime] NULL,
  [CreatedBy] [int] NULL,
  CONSTRAINT [PK_AccStockBatch] PRIMARY KEY CLUSTERED ([StockBatchID])
)
ON [PRIMARY]
GO