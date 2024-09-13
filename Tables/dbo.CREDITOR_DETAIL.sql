CREATE TABLE [dbo].[CREDITOR_DETAIL] (
  [LineID] [bigint] IDENTITY NOT FOR REPLICATION,
  [DocID] [bigint] NULL,
  [StockID] [bigint] NULL,
  [StockCode] [varchar](255) NULL,
  [StockDescription] [varchar](8000) NULL,
  [Qty] [float] NULL,
  [PriceCategoryID] [int] NULL,
  [CostPriceEx] [float] NULL,
  [PriceEx] [float] NULL,
  [DiscPerc] [float] NULL,
  [TaxTypeID] [int] NULL,
  [Tax] [float] NULL,
  [MarkupPerc] [float] NULL,
  [Comments] [varchar](2000) NULL,
  [ContainerID] [int] NULL,
  [GroupName] [varchar](500) NULL,
  [Rank] [int] NULL,
  [ClientID] [int] NULL,
  [ProjectID] [int] NULL,
  [DivisionID] [int] NULL,
  [ReportCategoryID] [int] NULL,
  [SerialNumber] [varchar](100) NULL,
  [StockAdjustDate] [datetime] NULL,
  [ShippingDocID] [bigint] NULL,
  [ComponentOfLineID] [bigint] NULL,
  [ETADate] [datetime] NULL,
  [AssetID] [int] NULL,
  [StockBatchID] [bigint] NULL,
  [HandlingFeePerc] [float] NULL,
  [JobDepartmentID] [int] NULL,
  [WaybillNum] [varchar](50) NULL,
  [UseLandedCost] [bit] NULL,
  [SplitQty] [float] NULL,
  [SplitLength] [float] NULL,
  [SplitWidth] [float] NULL,
  [SplitHeight] [float] NULL,
  [CostPriceExBeforeLC] [float] NULL,
  [LandedWeight] [float] NULL,
  [CostPriceExFromCustoms] [float] NULL,
  [CostPriceExAfterLC] [float] NULL,
  [PageNum] [int] NULL,
  [LineNum] [int] NULL,
  [MultiBillingLineID] [bigint] NULL,
  [UOM] [int] NULL,
  [StockGroupID] [int] NULL,
  CONSTRAINT [PK_CREDITOR_DETAIL] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_CREDITOR_DETAIL_AssetID]
  ON [dbo].[CREDITOR_DETAIL] ([AssetID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CREDITOR_DETAIL_ContainerID]
  ON [dbo].[CREDITOR_DETAIL] ([ContainerID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CREDITOR_DETAIL_DivisionID]
  ON [dbo].[CREDITOR_DETAIL] ([DivisionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CREDITOR_DETAIL_DocID]
  ON [dbo].[CREDITOR_DETAIL] ([DocID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CREDITOR_DETAIL_JobDepartmentID]
  ON [dbo].[CREDITOR_DETAIL] ([JobDepartmentID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CREDITOR_DETAIL_ProjectID]
  ON [dbo].[CREDITOR_DETAIL] ([ProjectID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CREDITOR_DETAIL_ReportCategoryID]
  ON [dbo].[CREDITOR_DETAIL] ([ReportCategoryID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CREDITOR_DETAIL_StockCode]
  ON [dbo].[CREDITOR_DETAIL] ([StockCode])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CREDITOR_DETAIL_StockID]
  ON [dbo].[CREDITOR_DETAIL] ([StockID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[CREDITOR_DETAIL]
  ADD CONSTRAINT [FK_CREDITOR_DETAIL_ASSET] FOREIGN KEY ([AssetID]) REFERENCES [dbo].[AccASSET] ([AssetID])
GO

ALTER TABLE [dbo].[CREDITOR_DETAIL]
  ADD CONSTRAINT [FK_CREDITOR_DETAIL_CLIENT] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[CREDITOR_DETAIL]
  ADD CONSTRAINT [FK_CREDITOR_DETAIL_CONTAINER] FOREIGN KEY ([ContainerID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[CREDITOR_DETAIL]
  ADD CONSTRAINT [FK_CREDITOR_DETAIL_DIVISION] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[CREDITOR_DETAIL]
  ADD CONSTRAINT [FK_CREDITOR_DETAIL_DOCID] FOREIGN KEY ([DocID]) REFERENCES [dbo].[CREDITOR_MASTER] ([DocID])
GO

ALTER TABLE [dbo].[CREDITOR_DETAIL]
  ADD CONSTRAINT [FK_CREDITOR_DETAIL_JOBDEPARTMENT] FOREIGN KEY ([JobDepartmentID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[CREDITOR_DETAIL]
  ADD CONSTRAINT [FK_CREDITOR_DETAIL_PRICECATEGORY] FOREIGN KEY ([PriceCategoryID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[CREDITOR_DETAIL]
  ADD CONSTRAINT [FK_CREDITOR_DETAIL_PROJECT] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO

ALTER TABLE [dbo].[CREDITOR_DETAIL]
  ADD CONSTRAINT [FK_CREDITOR_DETAIL_REPORTCATEGORY] FOREIGN KEY ([ReportCategoryID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[CREDITOR_DETAIL]
  ADD CONSTRAINT [FK_CREDITOR_DETAIL_STOCKBATCH] FOREIGN KEY ([StockBatchID]) REFERENCES [dbo].[AccStockBatch] ([StockBatchID])
GO

ALTER TABLE [dbo].[CREDITOR_DETAIL]
  ADD CONSTRAINT [FK_CREDITOR_DETAIL_TAXTYPE] FOREIGN KEY ([TaxTypeID]) REFERENCES [dbo].[AccTaxType] ([TaxTypeID])
GO