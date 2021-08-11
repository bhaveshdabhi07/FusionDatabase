CREATE TABLE [dbo].[AccStockTakeContainerBin] (
  [StockTakeContainerID] [bigint] IDENTITY,
  [DocID] [bigint] NULL,
  [ContainerID] [int] NULL,
  [BinID] [int] NULL,
  CONSTRAINT [PK_AccStockTakeContainer] PRIMARY KEY CLUSTERED ([StockTakeContainerID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccStockTakeContainerBin]
  ADD CONSTRAINT [FK_AccStockTakeContainer_ContainerID] FOREIGN KEY ([ContainerID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[AccStockTakeContainerBin]
  ADD CONSTRAINT [FK_AccStockTakeContainer_DocID] FOREIGN KEY ([DocID]) REFERENCES [dbo].[AccStockTakeMaster] ([DocID])
GO