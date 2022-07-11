CREATE TABLE [dbo].[BILLING_DETAIL] (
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
  [GroupName] [varchar](50) NULL,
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
  [Ignore] [bit] NULL,
  [SplitWidth] [float] NULL,
  [ControllerID] [int] NULL,
  [DriverID] [int] NULL,
  [DeliveryDate] [datetime] NULL,
  [IsDelivered] [bit] NULL,
  [QtyRecieved] [float] NULL,
  [SplitHeight] [float] NULL,
  [LineOther1] [int] NULL,
  [LineOther2] [int] NULL,
  [LineOther3] [int] NULL,
  [BillingViewID] [int] NULL,
  CONSTRAINT [PK_BILLING_DETAIL] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_BILLING_DETAIL_DivisionID]
  ON [dbo].[BILLING_DETAIL] ([DivisionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_BILLING_DETAIL_DocID]
  ON [dbo].[BILLING_DETAIL] ([DocID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_BILLING_DETAIL_JobDepartmentID]
  ON [dbo].[BILLING_DETAIL] ([JobDepartmentID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_BILLING_DETAIL_ReportCategoryID]
  ON [dbo].[BILLING_DETAIL] ([ReportCategoryID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_BILLING_DETAIL_StockCode]
  ON [dbo].[BILLING_DETAIL] ([StockCode])
  ON [PRIMARY]
GO

CREATE INDEX [IX_BILLING_DETAIL_StockID]
  ON [dbo].[BILLING_DETAIL] ([StockID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_BILLING_DETAIL_TaxTypeID]
  ON [dbo].[BILLING_DETAIL] ([TaxTypeID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[BILLING_DETAIL]
  ADD CONSTRAINT [FK_BILLING_DETAIL_AccASSET] FOREIGN KEY ([AssetID]) REFERENCES [dbo].[AccASSET] ([AssetID])
GO

ALTER TABLE [dbo].[BILLING_DETAIL]
  ADD CONSTRAINT [FK_BILLING_DETAIL_CLIENTID] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[BILLING_DETAIL]
  ADD CONSTRAINT [FK_BILLING_DETAIL_ContainerID] FOREIGN KEY ([ContainerID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[BILLING_DETAIL]
  ADD CONSTRAINT [FK_BILLING_DETAIL_DIVISIONID] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[BILLING_DETAIL]
  ADD CONSTRAINT [FK_BILLING_DETAIL_DOCID] FOREIGN KEY ([DocID]) REFERENCES [dbo].[BILLING_MASTER] ([DocID])
GO

ALTER TABLE [dbo].[BILLING_DETAIL]
  ADD CONSTRAINT [FK_BILLING_DETAIL_JOBDEPARTMENT] FOREIGN KEY ([JobDepartmentID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[BILLING_DETAIL]
  ADD CONSTRAINT [FK_BILLING_DETAIL_PRICECATEGORYID] FOREIGN KEY ([PriceCategoryID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[BILLING_DETAIL]
  ADD CONSTRAINT [FK_BILLING_DETAIL_PROJECTID] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO

ALTER TABLE [dbo].[BILLING_DETAIL]
  ADD CONSTRAINT [FK_BILLING_DETAIL_REPORTCATEGORYID] FOREIGN KEY ([ReportCategoryID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[BILLING_DETAIL]
  ADD CONSTRAINT [FK_BILLING_DETAIL_SupplierID] FOREIGN KEY ([SupplierID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[BILLING_DETAIL]
  ADD CONSTRAINT [FK_BILLING_DETAIL_TAXTYPEID] FOREIGN KEY ([TaxTypeID]) REFERENCES [dbo].[AccTaxType] ([TaxTypeID])
GO