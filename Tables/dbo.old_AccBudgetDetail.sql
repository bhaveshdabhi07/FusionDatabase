CREATE TABLE [dbo].[old_AccBudgetDetail] (
  [LineID] [int] IDENTITY,
  [StockDescription] [varchar](255) NULL,
  [Qty] [float] NULL,
  [Comments] [varchar](200) NULL,
  [PriceEx] [money] NULL,
  [PriceIncl] [money] NULL,
  [TotalIncl] [money] NULL,
  [EntityID] [int] NULL,
  [ProjectID] [int] NULL,
  [Actual] [money] NULL,
  [Cost] [money] NULL,
  [DocID] [int] NULL,
  [Billed] [money] NULL,
  [ActQty] [float] NULL,
  [ActPriceEx] [money] NULL,
  [ActCost] [money] NULL,
  [Comments2] [varchar](255) NULL,
  [CostPriceEx] [money] NULL,
  [isForecast] [bit] NULL,
  [ForecastDate] [datetime] NULL,
  [StockID] [int] NULL,
  [StockCode] [varchar](255) NULL,
  PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
GO