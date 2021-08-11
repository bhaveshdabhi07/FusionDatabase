CREATE TABLE [dbo].[ASSEMBLY_DETAIL] (
  [LineID] [bigint] IDENTITY,
  [SerialNumber] [varchar](100) NULL,
  [StockBatchID] [bigint] NULL,
  [ComponentOfLineID] [bigint] NULL,
  [DocID] [bigint] NULL,
  [StockID] [bigint] NULL,
  [StockCode] [varchar](255) NULL,
  [StockDescription] [varchar](8000) NULL,
  [Qty] [float] NULL,
  [CostPriceEx] [float] NULL,
  [Comments] [varchar](2000) NULL,
  [ContainerID] [int] NULL,
  [AdjustDate] [date] NULL,
  CONSTRAINT [PK_ASSEMBLY_DETAIL] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[ASSEMBLY_DETAIL]
  ADD CONSTRAINT [FK_ASSEMBLY_DETAIL_ASSEMBLY_DETAIL_ContainerID] FOREIGN KEY ([ContainerID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[ASSEMBLY_DETAIL]
  ADD CONSTRAINT [FK_ASSEMBLY_DETAIL_ASSEMBLY_DETAIL_DocID] FOREIGN KEY ([DocID]) REFERENCES [dbo].[ASSEMBLY_MASTER] ([DocID])
GO

ALTER TABLE [dbo].[ASSEMBLY_DETAIL]
  ADD CONSTRAINT [FK_ASSEMBLY_DETAIL_ASSEMBLY_DETAIL_StockID] FOREIGN KEY ([StockID]) REFERENCES [dbo].[AccStock] ([StockID])
GO