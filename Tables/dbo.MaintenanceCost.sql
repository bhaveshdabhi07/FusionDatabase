CREATE TABLE [dbo].[MaintenanceCost] (
  [LineID] [bigint] IDENTITY,
  [MaintenanceID] [int] NULL,
  [StockID] [bigint] NULL,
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
  [Comments] [varchar](100) NULL,
  [ContainerID] [int] NULL,
  [GroupName] [varchar](500) NULL,
  [ComponentOfLineID] [bigint] NULL,
  [SupplierID] [int] NULL,
  [DivisionID] [int] NULL,
  [ReportCategoryID] [int] NULL,
  [TotalIncl] [money] NULL,
  CONSTRAINT [PK_MaintenanceCost] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[MaintenanceCost]
  ADD CONSTRAINT [FK_MaintenanceCost_AccStock] FOREIGN KEY ([StockID]) REFERENCES [dbo].[AccStock] ([StockID])
GO

ALTER TABLE [dbo].[MaintenanceCost]
  ADD CONSTRAINT [FK_MaintenanceCost_AccTaxType] FOREIGN KEY ([TaxTypeID]) REFERENCES [dbo].[AccTaxType] ([TaxTypeID])
GO

ALTER TABLE [dbo].[MaintenanceCost]
  ADD CONSTRAINT [FK_MaintenanceCost_Entity] FOREIGN KEY ([SupplierID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[MaintenanceCost]
  ADD CONSTRAINT [FK_MaintenanceCost_LinkLookup] FOREIGN KEY ([ContainerID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[MaintenanceCost]
  ADD CONSTRAINT [FK_MaintenanceCost_Lookup_Division] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[MaintenanceCost]
  ADD CONSTRAINT [FK_MaintenanceCost_Lookup_PriceCategory] FOREIGN KEY ([PriceCategoryID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[MaintenanceCost]
  ADD CONSTRAINT [FK_MaintenanceCost_Lookup_ReportCategory] FOREIGN KEY ([ReportCategoryID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[MaintenanceCost]
  ADD CONSTRAINT [FK_MaintenanceCost_Maintenance] FOREIGN KEY ([MaintenanceID]) REFERENCES [dbo].[Maintenance] ([MaintenanceID])
GO