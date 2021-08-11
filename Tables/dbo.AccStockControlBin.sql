CREATE TABLE [dbo].[AccStockControlBin] (
  [StockControlBinID] [bigint] IDENTITY,
  [StockControlID] [bigint] NULL,
  [BinID] [int] NULL,
  [QtyAllocated] [float] NULL,
  [CreatedBy] [int] NULL,
  [CreatedDate] [datetime] NULL,
  CONSTRAINT [PK_AccStockControlBin] PRIMARY KEY CLUSTERED ([StockControlBinID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControlBin_BinID]
  ON [dbo].[AccStockControlBin] ([BinID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControlBin_StockControlID]
  ON [dbo].[AccStockControlBin] ([StockControlID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccStockControlBin]
  ADD CONSTRAINT [FK_AccStockControlBin_BinID] FOREIGN KEY ([BinID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[AccStockControlBin]
  ADD CONSTRAINT [FK_AccStockControlBin_StockControlID] FOREIGN KEY ([StockControlID]) REFERENCES [dbo].[AccStockControl] ([StockControlID])
GO