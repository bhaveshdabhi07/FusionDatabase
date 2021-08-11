CREATE TABLE [dbo].[AccStockTakeStockType] (
  [StockTakeStockTypeID] [bigint] IDENTITY,
  [DocID] [bigint] NULL,
  [StockTypeID] [int] NULL,
  CONSTRAINT [PK_AccStockTakeStockType] PRIMARY KEY CLUSTERED ([StockTakeStockTypeID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockTakeStockType_DocID]
  ON [dbo].[AccStockTakeStockType] ([DocID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockTakeStockType_StockTypeID]
  ON [dbo].[AccStockTakeStockType] ([StockTypeID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccStockTakeStockType]
  ADD CONSTRAINT [FK_AccStockTakeStockType_AccStockTakeMaster_DocID] FOREIGN KEY ([DocID]) REFERENCES [dbo].[AccStockTakeMaster] ([DocID])
GO