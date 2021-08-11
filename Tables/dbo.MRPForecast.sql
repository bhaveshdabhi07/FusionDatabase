CREATE TABLE [dbo].[MRPForecast] (
  [MRPForecastID] [bigint] IDENTITY,
  [StockID] [bigint] NULL,
  [DivisionID] [int] NULL,
  [DateModified] [datetime] NULL,
  [ForecastDate] [datetime] NULL,
  [ProjectedGrowthPerc] [float] NULL,
  [ProjectedQty] [float] NULL,
  [UserDefinedQty] [float] NULL,
  [UserID] [int] NULL,
  [DateCreated] [datetime] NULL,
  [SupplierID] [int] NULL,
  [ForecastDateFrom] [datetime] NULL,
  [ForecastDateTo] [datetime] NULL,
  [Comments] [varchar](4000) NULL,
  CONSTRAINT [PK_MRPForecast] PRIMARY KEY CLUSTERED ([MRPForecastID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_MRPForecast_Division]
  ON [dbo].[MRPForecast] ([DivisionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_MRPForecast_ForecastDate]
  ON [dbo].[MRPForecast] ([ForecastDateFrom])
  ON [PRIMARY]
GO

CREATE INDEX [IX_MRPForecast_StockID]
  ON [dbo].[MRPForecast] ([StockID])
  ON [PRIMARY]
GO