CREATE TABLE [dbo].[AccStockHistory] (
  [HistoryID] [int] IDENTITY,
  [StockID] [bigint] NULL,
  [PriceCategoryID] [bigint] NULL,
  [DateChanged] [datetime] NULL,
  [ChangedFromSupplierID] [bigint] NULL,
  [StockPriceID] [int] NULL
)
ON [PRIMARY]
GO