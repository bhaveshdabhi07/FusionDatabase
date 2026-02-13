CREATE TABLE [dbo].[AccStockControlReserved] (
  [StockControlID] [bigint] IDENTITY,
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
  CONSTRAINT [PK_AccStockControlReserved] PRIMARY KEY CLUSTERED ([StockControlID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControlReserved_ContainerID]
  ON [dbo].[AccStockControlReserved] ([ContainerID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControlReserved_DivisionID]
  ON [dbo].[AccStockControlReserved] ([DivisionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControlReserved_DocID]
  ON [dbo].[AccStockControlReserved] ([DocID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControlReserved_DocType]
  ON [dbo].[AccStockControlReserved] ([DocType])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControlReserved_JobDepartmentID]
  ON [dbo].[AccStockControlReserved] ([JobDepartmentID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControlReserved_LineID]
  ON [dbo].[AccStockControlReserved] ([LineID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControlReserved_ProjectID]
  ON [dbo].[AccStockControlReserved] ([ProjectID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControlReserved_ReportCategoryID]
  ON [dbo].[AccStockControlReserved] ([ReportCategoryID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStockControlReserved_StockID]
  ON [dbo].[AccStockControlReserved] ([StockID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccStockControlReserved]
  ADD CONSTRAINT [FK_AccStockControlReserved_CONTAINER] FOREIGN KEY ([ContainerID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[AccStockControlReserved]
  ADD CONSTRAINT [FK_AccStockControlReserved_DIVISION] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccStockControlReserved]
  ADD CONSTRAINT [FK_AccStockControlReserved_JOBDEPARTMENTID] FOREIGN KEY ([JobDepartmentID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccStockControlReserved]
  ADD CONSTRAINT [FK_AccStockControlReserved_PROJECT] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO

ALTER TABLE [dbo].[AccStockControlReserved]
  ADD CONSTRAINT [FK_AccStockControlReserved_PURCHASEDBY] FOREIGN KEY ([PurchasedBy]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccStockControlReserved]
  ADD CONSTRAINT [FK_AccStockControlReserved_REPORTCATEGORY] FOREIGN KEY ([ReportCategoryID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccStockControlReserved]
  ADD CONSTRAINT [FK_AccStockControlReserved_SOLDBY] FOREIGN KEY ([SoldBy]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccStockControlReserved]
  ADD CONSTRAINT [FK_AccStockControlReserved_STOCKBATCH] FOREIGN KEY ([StockBatchID]) REFERENCES [dbo].[AccStockBatch] ([StockBatchID])
GO

ALTER TABLE [dbo].[AccStockControlReserved]
  ADD CONSTRAINT [FK_AccStockControlReserved_STOCKID] FOREIGN KEY ([StockID]) REFERENCES [dbo].[AccStock] ([StockID])
GO