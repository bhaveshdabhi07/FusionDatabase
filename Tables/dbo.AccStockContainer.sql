CREATE TABLE [dbo].[AccStockContainer] (
  [StockContainerID] [bigint] IDENTITY,
  [StockID] [bigint] NULL,
  [ContainerID] [bigint] NULL,
  [BinID] [bigint] NULL,
  CONSTRAINT [PK_AccStockContainer] PRIMARY KEY CLUSTERED ([StockContainerID])
)
ON [PRIMARY]
GO