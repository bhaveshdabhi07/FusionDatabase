CREATE TABLE [dbo].[Job_Stock] (
  [LineID] [bigint] IDENTITY NOT FOR REPLICATION,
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
  [IsMarginBased] [bit] NULL,
  [MarkupPerc] [float] NULL,
  [WastePerc] [float] NULL,
  [Comments] [varchar](1000) NULL,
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
  [IsAdditional] [bit] NULL,
  [StockTransferID] [int] NULL,
  [StockTransferDetailID] [int] NULL,
  [DocID] [int] NULL,
  [ActQty] [float] NULL,
  [ActCostPriceEx] [money] NULL,
  [ActPriceEx] [money] NULL,
  [ActBilled] [money] NULL,
  [RecComments] [varchar](1000) NULL,
  [TotalIncl] [money] NULL,
  [PriceIncl] [money] NULL,
  [SerialNumber] [varchar](255) NULL,
  [AccommodationID] [int] NULL,
  [AssetID] [int] NULL,
  [StockBatchID] [int] NULL,
  [JobDepartmentID] [int] NULL,
  [SplitQty] [float] NULL,
  [SplitLength] [float] NULL,
  [WaybillNum] [varchar](150) NULL,
  [IsRental] [bit] NULL,
  [SplitWidth] [float] NULL,
  [SplitHeight] [float] NULL,
  [CustomFieldID] [int] NULL,
  [Occurence] [int] NULL,
  [PlusUDFFeild] [int] NULL,
  [HandlingFeePerc] [float] NULL,
  CONSTRAINT [PK_Job_Stock] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_Job_Stock_AssetID]
  ON [dbo].[Job_Stock] ([AssetID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Job_Stock_ContainerID]
  ON [dbo].[Job_Stock] ([ContainerID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Job_Stock_DivisionID]
  ON [dbo].[Job_Stock] ([DivisionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Job_Stock_DocID]
  ON [dbo].[Job_Stock] ([DocID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Job_Stock_JobDepartmentID]
  ON [dbo].[Job_Stock] ([JobDepartmentID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Job_Stock_ProjectID]
  ON [dbo].[Job_Stock] ([ProjectID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Job_Stock_ReportCategoryID]
  ON [dbo].[Job_Stock] ([ReportCategoryID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Job_Stock_SupplierID]
  ON [dbo].[Job_Stock] ([SupplierID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[Job_Stock]
  ADD CONSTRAINT [FK_Job_Stock_Job_Stock_ContainerID] FOREIGN KEY ([ContainerID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[Job_Stock]
  ADD CONSTRAINT [FK_Job_Stock_Job_Stock_DivisionID] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[Job_Stock]
  ADD CONSTRAINT [FK_Job_Stock_Job_Stock_DocID] FOREIGN KEY ([DocID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO

ALTER TABLE [dbo].[Job_Stock]
  ADD CONSTRAINT [FK_Job_Stock_Job_Stock_PriceCategoryID] FOREIGN KEY ([PriceCategoryID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[Job_Stock]
  ADD CONSTRAINT [FK_Job_Stock_Job_Stock_ProjectID] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO

ALTER TABLE [dbo].[Job_Stock]
  ADD CONSTRAINT [FK_Job_Stock_Job_Stock_ReportCategoryID] FOREIGN KEY ([ReportCategoryID]) REFERENCES [dbo].[Lookup] ([LookupID]) ON UPDATE CASCADE
GO

ALTER TABLE [dbo].[Job_Stock]
  ADD CONSTRAINT [FK_Job_Stock_Job_Stock_SupplierID] FOREIGN KEY ([SupplierID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[Job_Stock]
  ADD CONSTRAINT [FK_Job_Stock_Job_Stock_TaxTypeID] FOREIGN KEY ([TaxTypeID]) REFERENCES [dbo].[AccTaxType] ([TaxTypeID])
GO

ALTER TABLE [dbo].[Job_Stock]
  ADD CONSTRAINT [FK_Job_Stock_JOBDEPARTMENTID] FOREIGN KEY ([JobDepartmentID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO