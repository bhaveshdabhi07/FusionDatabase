CREATE TABLE [dbo].[AccASSET] (
  [AssetID] [int] IDENTITY,
  [StockID] [bigint] NULL,
  [DateAquired] [datetime] NULL,
  [Lifespan] [int] NULL,
  [SalvageValue] [money] NULL,
  [Cost] [money] NULL,
  [VatPerc] [float] NULL,
  [SerialNo] [varchar](255) NULL,
  [DepType] [varchar](100) NULL,
  [Notes] [varchar](1000) NULL,
  [DocID] [int] NULL,
  [depRate] [float] NULL,
  [DivisionID] [int] NULL,
  [DateCreated] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [CompanyBarcode] [varchar](50) NULL,
  [AssetTypeID] [int] NULL,
  [CompanyLocation] [int] NULL,
  [RefNo] [varchar](500) NULL,
  [StatusID] [int] NULL,
  [IsDisposed] [bit] NULL,
  [DisposalDate] [datetime] NULL,
  [GLCodeID] [int] NULL,
  [AccumulationGLCodeID] [int] NULL,
  [ReportCategoryID] [int] NULL,
  [ActualDateAcquired] [datetime] NULL,
  [JobDepartmentID] [int] NULL,
  [StaffID] [int] NULL,
  [Model] [varchar](1000) NULL,
  [Make] [bigint] NULL,
  [Peripherals] [varchar](4000) NULL,
  [DateReturned] [datetime] NULL,
  [GPSLocation] [varchar](100) NULL,
  [SupplierID] [int] NULL,
  [RestrictToContainerID] [int] NULL,
  [Description] [varchar](2000) NULL,
  [Additional1] [int] NULL,
  [Additional2] [varchar](200) NULL,
  [Additional3] [int] NULL,
  [Additional4] [nvarchar](1000) NULL,
  [Additional5] [nvarchar](1000) NULL,
  [SalesRegionID] [int] NULL,
  CONSTRAINT [PK_AccASSET] PRIMARY KEY CLUSTERED ([AssetID])
)
ON [PRIMARY]
GO

CREATE INDEX [FK_AccAsset_AssetID]
  ON [dbo].[AccASSET] ([AssetID])
  ON [PRIMARY]
GO

CREATE INDEX [FK_AccAsset_SerialNumber]
  ON [dbo].[AccASSET] ([SerialNo])
  ON [PRIMARY]
GO

CREATE INDEX [FK_AccAsset_StockID]
  ON [dbo].[AccASSET] ([StockID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccASSET_JobDepartmentID]
  ON [dbo].[AccASSET] ([JobDepartmentID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccASSET_SupplierID]
  ON [dbo].[AccASSET] ([SupplierID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccASSET]
  ADD CONSTRAINT [FK_AccASSET_AccASSET_SupplierID] FOREIGN KEY ([SupplierID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[AccASSET]
  ADD CONSTRAINT [FK_AccASSET_Additional3_Lookup] FOREIGN KEY ([Additional3]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccASSET]
  ADD CONSTRAINT [FK_AccASSET_AssetTypeID] FOREIGN KEY ([AssetTypeID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccASSET]
  ADD CONSTRAINT [FK_AccASSET_DivisionID] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccASSET]
  ADD CONSTRAINT [FK_AccASSET_JOBDEPARTMENTID] FOREIGN KEY ([JobDepartmentID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccASSET]
  ADD CONSTRAINT [FK_AccASSET_Lookup] FOREIGN KEY ([SalesRegionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccASSET]
  ADD CONSTRAINT [FK_AccASSET_Lookup_Additional1] FOREIGN KEY ([Additional1]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccASSET]
  ADD CONSTRAINT [FK_AccASSET_ReportCategoryID] FOREIGN KEY ([ReportCategoryID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccASSET]
  ADD CONSTRAINT [FK_AccASSET_StockID] FOREIGN KEY ([StockID]) REFERENCES [dbo].[AccStock] ([StockID])
GO

ALTER TABLE [dbo].[AccASSET]
  ADD CONSTRAINT [FK_AssetContainer] FOREIGN KEY ([RestrictToContainerID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO