CREATE TABLE [dbo].[COST_ESTIMATE_DETAIL] (
  [LineID] [bigint] IDENTITY NOT FOR REPLICATION,
  [DocID] [bigint] NULL,
  [StockID] [bigint] NULL,
  [StockCode] [varchar](255) NULL,
  [StockDescription] [varchar](6000) NULL,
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
  [Comments] [nvarchar](max) NULL,
  [ContainerID] [int] NULL,
  [GroupName] [varchar](500) NULL,
  [ComponentOfLineID] [bigint] NULL,
  [Rank] [int] NULL,
  [SupplierID] [int] NULL,
  [ClientID] [int] NULL,
  [ProjectID] [int] NULL,
  [AddToBudget] [bit] NULL,
  [BudgetDate] [datetime] NULL,
  [ShippingDocID] [bigint] NULL,
  [DivisionID] [int] NULL,
  [ReportCategoryID] [int] NULL,
  [GuardLineID] [int] NULL,
  [UseLandedCost] [bit] NULL,
  [RentalLineID] [bigint] NULL,
  [ETADate] [datetime] NULL,
  [StockBatchID] [bigint] NULL,
  [HandlingFeePerc] [float] NULL,
  [ConfigID] [bigint] NULL,
  [BufferPerc] [float] NULL,
  [BufferPrice] [float] NULL,
  [AssetID] [int] NULL,
  [JobDepartmentID] [int] NULL,
  [Currency_Type] [varchar](50) NULL,
  [Currency_ROE] [float] NULL,
  [ROE_Amount] [float] NULL,
  [SubGroupName] [varchar](50) NULL,
  [SplitHeight] [float] NULL,
  [SplitWidth] [float] NULL,
  [Additional_Text] [nvarchar](max) NULL,
  [Additional1] [varchar](1000) NULL,
  [Additional2] [varchar](1000) NULL,
  [Additional3] [varchar](1000) NULL,
  [Additional4] [varchar](1000) NULL,
  [Additional5] [varchar](1000) NULL,
  [Additional6] [varchar](1000) NULL,
  [Additional7] [varchar](1000) NULL,
  [Additional8] [varchar](1000) NULL,
  [Additional9] [varchar](1000) NULL,
  [Additional10] [varchar](1000) NULL,
  [RevisedToLineID] [bigint] NULL,
  [StaffID] [int] NULL,
  CONSTRAINT [PK_COST_ESTIMATE_DETAIL] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_COST_ESTIMATE_DETAIL_ClientID]
  ON [dbo].[COST_ESTIMATE_DETAIL] ([ClientID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_COST_ESTIMATE_DETAIL_ContainerID]
  ON [dbo].[COST_ESTIMATE_DETAIL] ([ContainerID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_COST_ESTIMATE_DETAIL_DivisionID]
  ON [dbo].[COST_ESTIMATE_DETAIL] ([DivisionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_COST_ESTIMATE_DETAIL_DocID]
  ON [dbo].[COST_ESTIMATE_DETAIL] ([DocID] DESC)
  ON [PRIMARY]
GO

CREATE INDEX [IX_COST_ESTIMATE_DETAIL_JobDepartmentID]
  ON [dbo].[COST_ESTIMATE_DETAIL] ([JobDepartmentID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_COST_ESTIMATE_DETAIL_PriceCategoryID]
  ON [dbo].[COST_ESTIMATE_DETAIL] ([PriceCategoryID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_COST_ESTIMATE_DETAIL_ProjectID]
  ON [dbo].[COST_ESTIMATE_DETAIL] ([ProjectID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_COST_ESTIMATE_DETAIL_ReportCategoryID]
  ON [dbo].[COST_ESTIMATE_DETAIL] ([ReportCategoryID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_COST_ESTIMATE_DETAIL_StockCode]
  ON [dbo].[COST_ESTIMATE_DETAIL] ([StockCode])
  ON [PRIMARY]
GO

CREATE INDEX [IX_COST_ESTIMATE_DETAIL_StockID]
  ON [dbo].[COST_ESTIMATE_DETAIL] ([StockID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_COST_ESTIMATE_DETAIL_SupplierID]
  ON [dbo].[COST_ESTIMATE_DETAIL] ([SupplierID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_COST_ESTIMATE_DETAIL_TaxTypeID]
  ON [dbo].[COST_ESTIMATE_DETAIL] ([TaxTypeID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[COST_ESTIMATE_DETAIL]
  ADD CONSTRAINT [FK_COST_ESTIMATE_DETAIL_CONTAINER] FOREIGN KEY ([ContainerID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[COST_ESTIMATE_DETAIL]
  ADD CONSTRAINT [FK_COST_ESTIMATE_DETAIL_DIVISION] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[COST_ESTIMATE_DETAIL]
  ADD CONSTRAINT [FK_COST_ESTIMATE_DETAIL_DOCID] FOREIGN KEY ([DocID]) REFERENCES [dbo].[COST_ESTIMATE_MASTER] ([DocID])
GO

ALTER TABLE [dbo].[COST_ESTIMATE_DETAIL]
  ADD CONSTRAINT [FK_COST_ESTIMATE_DETAIL_JOBDEPARTMENT] FOREIGN KEY ([JobDepartmentID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[COST_ESTIMATE_DETAIL]
  ADD CONSTRAINT [FK_COST_ESTIMATE_DETAIL_PRICECATEGORY] FOREIGN KEY ([PriceCategoryID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[COST_ESTIMATE_DETAIL]
  ADD CONSTRAINT [FK_COST_ESTIMATE_DETAIL_PROJECT] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO

ALTER TABLE [dbo].[COST_ESTIMATE_DETAIL]
  ADD CONSTRAINT [FK_COST_ESTIMATE_DETAIL_REPORTCATEGORY] FOREIGN KEY ([ReportCategoryID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[COST_ESTIMATE_DETAIL]
  ADD CONSTRAINT [FK_COST_ESTIMATE_DETAIL_SUPPLIER] FOREIGN KEY ([SupplierID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[COST_ESTIMATE_DETAIL]
  ADD CONSTRAINT [FK_COST_ESTIMATE_DETAIL_TAXTYPE] FOREIGN KEY ([TaxTypeID]) REFERENCES [dbo].[AccTaxType] ([TaxTypeID])
GO