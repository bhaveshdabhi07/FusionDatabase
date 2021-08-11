CREATE TABLE [dbo].[AccStockForecast] (
  [StockForecastID] [bigint] IDENTITY,
  [StockID] [int] NULL,
  [ForecastQty] [float] NULL,
  [ForecastDate] [datetime] NULL,
  [SupplierID] [int] NULL,
  CONSTRAINT [PK_AccStockForecast] PRIMARY KEY CLUSTERED ([StockForecastID])
)
ON [PRIMARY]
GO