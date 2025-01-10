CREATE TABLE [dbo].[AccStockTake] (
  [AccStockTakeID] [bigint] IDENTITY NOT FOR REPLICATION,
  [StockID] [bigint] NULL,
  [DateCaptured] [datetime] NULL,
  [QtyCaptured] [float] NULL,
  [CapturedBy] [int] NULL,
  [ContainerID] [int] NULL,
  [AdjustStock] [bit] NULL,
  [QtyOnSystem] [float] NULL,
  [NewQty] [float] NULL,
  [DivisionID] [int] NULL,
  [CreatedBy] [int] NULL,
  [SerialNumber] [varchar](100) NULL,
  [sDescription] [varchar](255) NULL,
  [Length] [float] NULL,
  [StockBatchID] [bigint] NULL,
  [Width] [float] NULL,
  [Height] [float] NULL,
  [UnitPurchasePriceEx] [float] NULL,
  [DocID] [bigint] NULL,
  [QtyConfirmed] [float] NULL,
  [BinID] [int] NULL,
  [OnHold] [bit] NULL,
  CONSTRAINT [PK_AccStockTake] PRIMARY KEY CLUSTERED ([AccStockTakeID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockTake_CapturedBy]
  ON [dbo].[AccStockTake] ([CapturedBy])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockTake_ContainerID]
  ON [dbo].[AccStockTake] ([ContainerID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockTake_CreatedBy]
  ON [dbo].[AccStockTake] ([CreatedBy])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockTake_DivisionID]
  ON [dbo].[AccStockTake] ([DivisionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockTake_StockBatchID]
  ON [dbo].[AccStockTake] ([StockBatchID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockTake_StockID]
  ON [dbo].[AccStockTake] ([StockID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccStockTake]
  ADD CONSTRAINT [FK_AccStockTake_AccStockTake_CapturedBy] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[AccStockTake]
  ADD CONSTRAINT [FK_AccStockTake_AccStockTake_ContainerID] FOREIGN KEY ([ContainerID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[AccStockTake]
  ADD CONSTRAINT [FK_AccStockTake_AccStockTake_DivisionID] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccStockTake]
  ADD CONSTRAINT [FK_AccStockTake_AccStockTake_DocID] FOREIGN KEY ([DocID]) REFERENCES [dbo].[AccStockTakeMaster] ([DocID])
GO

ALTER TABLE [dbo].[AccStockTake]
  ADD CONSTRAINT [FK_AccStockTake_AccStockTake_StockID] FOREIGN KEY ([StockID]) REFERENCES [dbo].[AccStock] ([StockID])
GO