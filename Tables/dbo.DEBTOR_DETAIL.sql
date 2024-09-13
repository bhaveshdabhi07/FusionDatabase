CREATE TABLE [dbo].[DEBTOR_DETAIL] (
  [LineID] [bigint] IDENTITY NOT FOR REPLICATION,
  [DocID] [bigint] NULL,
  [StockID] [bigint] NULL,
  [StockCode] [varchar](255) NULL,
  [StockDescription] [varchar](8000) NULL,
  [Qty] [float] NULL,
  [SplitQty] [float] NULL,
  [SplitLength] [float] NULL,
  [PriceCategoryID] [int] NULL,
  [CostPriceEx] [float] NULL,
  [PriceEx] [float] NULL,
  [DiscPerc] [float] NULL,
  [TaxTypeID] [int] NULL,
  [Tax] [float] NULL,
  [IsMarginBased] [bit] NULL,
  [MarkupPerc] [float] NULL,
  [WastePerc] [float] NULL,
  [Comments] [varchar](2000) NULL,
  [ContainerID] [int] NULL,
  [GroupName] [varchar](500) NULL,
  [ComponentOfLineID] [bigint] NULL,
  [Rank] [int] NULL,
  [SupplierID] [int] NULL,
  [ClientID] [int] NULL,
  [ProjectID] [int] NULL,
  [DivisionID] [int] NULL,
  [ReportCategoryID] [int] NULL,
  [Timesheetid] [int] NULL,
  [SerialNumber] [varchar](100) NULL,
  [StockAdjustDate] [datetime] NULL,
  [UseLandedCost] [bit] NULL,
  [RentalLineID] [bigint] NULL,
  [IsPurchased] [bit] NULL,
  [ETADate] [datetime] NULL,
  [AssetID] [int] NULL,
  [StockBatchID] [bigint] NULL,
  [HandlingFeePerc] [float] NULL,
  [JobDepartmentID] [int] NULL,
  [BufferPerc] [float] NULL,
  [BufferPrice] [float] NULL,
  [Currency_Type] [varchar](10) NULL,
  [Currency_ROE] [float] NULL,
  [ROE_Amount] [float] NULL,
  [WaybillNum] [varchar](50) NULL,
  [SplitHeight] [float] NULL,
  [SplitWidth] [float] NULL,
  [DeliveryDate] [datetime] NULL,
  [IsDelivered] [bit] NULL,
  [QtyRecieved] [float] NULL,
  [MultiBillingLineID] [bigint] NULL,
  [UOM] [int] NULL,
  [ForAssetID] [int] NULL,
  [StockGroupID] [int] NULL,
  CONSTRAINT [PK_DEBTOR_DETAIL] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_DEBTOR_DETAIL_AssetID]
  ON [dbo].[DEBTOR_DETAIL] ([AssetID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DEBTOR_DETAIL_ContainerID]
  ON [dbo].[DEBTOR_DETAIL] ([ContainerID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DEBTOR_DETAIL_DivisionID]
  ON [dbo].[DEBTOR_DETAIL] ([DivisionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DEBTOR_DETAIL_DocID]
  ON [dbo].[DEBTOR_DETAIL] ([DocID] DESC)
  ON [PRIMARY]
GO

CREATE INDEX [IX_DEBTOR_DETAIL_JobDepartmentID]
  ON [dbo].[DEBTOR_DETAIL] ([JobDepartmentID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DEBTOR_DETAIL_ProjectID]
  ON [dbo].[DEBTOR_DETAIL] ([ProjectID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DEBTOR_DETAIL_ReportCategoryID]
  ON [dbo].[DEBTOR_DETAIL] ([ReportCategoryID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DEBTOR_DETAIL_StockCode]
  ON [dbo].[DEBTOR_DETAIL] ([StockCode])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DEBTOR_DETAIL_StockID]
  ON [dbo].[DEBTOR_DETAIL] ([StockID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[DEBTOR_DETAIL]
  ADD CONSTRAINT [FK_DEBTOR_DETAIL_ASSET] FOREIGN KEY ([LineID]) REFERENCES [dbo].[DEBTOR_DETAIL] ([LineID])
GO

ALTER TABLE [dbo].[DEBTOR_DETAIL]
  ADD CONSTRAINT [FK_DEBTOR_DETAIL_CONTAINER] FOREIGN KEY ([ContainerID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[DEBTOR_DETAIL]
  ADD CONSTRAINT [FK_DEBTOR_DETAIL_DIVISION] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[DEBTOR_DETAIL]
  ADD CONSTRAINT [FK_DEBTOR_DETAIL_DOCID] FOREIGN KEY ([DocID]) REFERENCES [dbo].[DEBTOR_MASTER] ([DocID])
GO

ALTER TABLE [dbo].[DEBTOR_DETAIL]
  ADD CONSTRAINT [FK_DEBTOR_DETAIL_JOBDEPARTMENT] FOREIGN KEY ([JobDepartmentID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[DEBTOR_DETAIL]
  ADD CONSTRAINT [FK_DEBTOR_DETAIL_PRICECATEGORY] FOREIGN KEY ([PriceCategoryID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[DEBTOR_DETAIL]
  ADD CONSTRAINT [FK_DEBTOR_DETAIL_PROJECT] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO

ALTER TABLE [dbo].[DEBTOR_DETAIL]
  ADD CONSTRAINT [FK_DEBTOR_DETAIL_REPORTCATEGORY] FOREIGN KEY ([ReportCategoryID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[DEBTOR_DETAIL]
  ADD CONSTRAINT [FK_DEBTOR_DETAIL_STOCKBATCH] FOREIGN KEY ([StockBatchID]) REFERENCES [dbo].[AccStockBatch] ([StockBatchID])
GO

ALTER TABLE [dbo].[DEBTOR_DETAIL]
  ADD CONSTRAINT [FK_DEBTOR_DETAIL_SUPPLIER] FOREIGN KEY ([SupplierID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[DEBTOR_DETAIL]
  ADD CONSTRAINT [FK_DEBTOR_DETAIL_TAXTYPE] FOREIGN KEY ([TaxTypeID]) REFERENCES [dbo].[AccTaxType] ([TaxTypeID])
GO