CREATE TABLE [dbo].[AccStockControl] (
  [StockControlID] [bigint] IDENTITY NOT FOR REPLICATION,
  [StockID] [bigint] NULL,
  [DocID] [bigint] NULL,
  [DocType] [varchar](50) NULL,
  [LineID] [bigint] NULL,
  [AdjustDate] [datetime] NULL,
  [Qty] [float] NULL,
  [PurchasedBy] [int] NULL,
  [SoldBy] [int] NULL,
  [Ratio] [float] NULL,
  [SerialNumber] [varchar](255) NULL,
  [UnitSellingPriceEx] [float] NULL,
  [UnitPurchasePriceEx] [float] NULL,
  [DivisionID] [int] NULL,
  [ContainerID] [int] NULL,
  [Comments] [varchar](100) NULL,
  [ReportCategoryID] [int] NULL,
  [IsReserved] [bit] NULL,
  [Length] [float] NULL,
  [Width] [float] NULL,
  [ProjectID] [int] NULL,
  [StockBatchID] [bigint] NULL,
  [JobDepartmentID] [int] NULL,
  [Height] [float] NULL,
  [IsVerified] [bit] NULL,
  [SplitQty] [float] NULL,
  [ShippingContainerID] [bigint] NULL,
  [PageNum] [int] NULL,
  [LineNum] [int] NULL,
  [StockGroupID] [int] NULL,
  CONSTRAINT [PK_AccStockControl] PRIMARY KEY CLUSTERED ([StockControlID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControl_ContainerID]
  ON [dbo].[AccStockControl] ([ContainerID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControl_DivisionID]
  ON [dbo].[AccStockControl] ([DivisionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControl_DocID]
  ON [dbo].[AccStockControl] ([DocID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControl_DocType]
  ON [dbo].[AccStockControl] ([DocType])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControl_JobDepartmentID]
  ON [dbo].[AccStockControl] ([JobDepartmentID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControl_LineID]
  ON [dbo].[AccStockControl] ([LineID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControl_ProjectID]
  ON [dbo].[AccStockControl] ([ProjectID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControl_ReportCategoryID]
  ON [dbo].[AccStockControl] ([ReportCategoryID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControl_StockID]
  ON [dbo].[AccStockControl] ([StockID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccStockControl]
  ADD CONSTRAINT [FK_AccStockControl_CONTAINER] FOREIGN KEY ([ContainerID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[AccStockControl]
  ADD CONSTRAINT [FK_AccStockControl_DIVISION] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccStockControl]
  ADD CONSTRAINT [FK_AccStockControl_JOBDEPARTMENTID] FOREIGN KEY ([JobDepartmentID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccStockControl]
  ADD CONSTRAINT [FK_AccStockControl_PROJECT] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO

ALTER TABLE [dbo].[AccStockControl]
  ADD CONSTRAINT [FK_AccStockControl_PURCHASEDBY] FOREIGN KEY ([PurchasedBy]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccStockControl]
  ADD CONSTRAINT [FK_AccStockControl_REPORTCATEGORY] FOREIGN KEY ([ReportCategoryID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccStockControl]
  ADD CONSTRAINT [FK_AccStockControl_SOLDBY] FOREIGN KEY ([SoldBy]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccStockControl]
  ADD CONSTRAINT [FK_AccStockControl_STOCKBATCH] FOREIGN KEY ([StockBatchID]) REFERENCES [dbo].[AccStockBatch] ([StockBatchID])
GO

ALTER TABLE [dbo].[AccStockControl]
  ADD CONSTRAINT [FK_AccStockControl_STOCKID] FOREIGN KEY ([StockID]) REFERENCES [dbo].[AccStock] ([StockID])
GO