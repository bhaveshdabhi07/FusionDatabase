CREATE TABLE [dbo].[AccStockControlValuation] (
  [COSID] [bigint] IDENTITY,
  [StockControlID] [bigint] NULL,
  [DocID] [bigint] NULL,
  [DocType] [varchar](50) NULL,
  [StockID] [bigint] NULL,
  [AdjustDate] [datetime] NULL,
  [AdjustQty] [float] NULL,
  [TotalQty] [float] NULL,
  [LastUnitPrice] [float] NULL,
  [DivisionID] [int] NULL,
  [ContainerID] [int] NULL,
  [StockBatchID] [bigint] NULL,
  [StockValuationMethod] [int] NULL,
  [QtyRemaining] [float] NULL,
  [CalculatedUnitCost] [float] NULL,
  [CalculatedCost] [float] NULL,
  [PreviousCOSIDs] [varchar](5000) NULL,
  [RollingBalance] [float] NULL,
  CONSTRAINT [PK_AccStockControlValuation] PRIMARY KEY CLUSTERED ([COSID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControlValuation_ContainerID]
  ON [dbo].[AccStockControlValuation] ([ContainerID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControlValuation_DivisionID]
  ON [dbo].[AccStockControlValuation] ([DivisionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControlValuation_DocID]
  ON [dbo].[AccStockControlValuation] ([DocID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControlValuation_DocType]
  ON [dbo].[AccStockControlValuation] ([DocType])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControlValuation_StockControlID]
  ON [dbo].[AccStockControlValuation] ([StockControlID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControlValuation_StockID]
  ON [dbo].[AccStockControlValuation] ([StockID])
  ON [PRIMARY]
GO