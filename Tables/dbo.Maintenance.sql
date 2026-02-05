CREATE TABLE [dbo].[Maintenance] (
  [MaintenanceID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [MachineID] [int] NULL,
  [AssetID] [int] NULL,
  [TypeID] [int] NULL,
  [StatusID] [int] NULL,
  [FrequencyID] [int] NULL,
  [DateCreated] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [DateModified] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  [Notes] [varchar](2000) NULL,
  CONSTRAINT [PK_Maintenance] PRIMARY KEY CLUSTERED ([MaintenanceID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[Maintenance]
  ADD CONSTRAINT [FK_Maintenance_AccASSET] FOREIGN KEY ([AssetID]) REFERENCES [dbo].[AccASSET] ([AssetID])
GO

ALTER TABLE [dbo].[Maintenance]
  ADD CONSTRAINT [FK_Maintenance_Entity] FOREIGN KEY ([EntityID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[Maintenance]
  ADD CONSTRAINT [FK_Maintenance_EntityContact] FOREIGN KEY ([EntityContactID]) REFERENCES [dbo].[EntityContact] ([EntityContactID])
GO

ALTER TABLE [dbo].[Maintenance]
  ADD CONSTRAINT [FK_Maintenance_Lookup_Frequency] FOREIGN KEY ([FrequencyID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[Maintenance]
  ADD CONSTRAINT [FK_Maintenance_Lookup_Status] FOREIGN KEY ([StatusID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[Maintenance]
  ADD CONSTRAINT [FK_Maintenance_Lookup_Type] FOREIGN KEY ([TypeID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[Maintenance]
  ADD CONSTRAINT [FK_Maintenance_MachineDetails] FOREIGN KEY ([MachineID]) REFERENCES [dbo].[MachineDetails] ([MachineConfigID])
GO

ALTER TABLE [dbo].[Maintenance]
  ADD CONSTRAINT [FK_Maintenance_Users_CreatedBy] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[Maintenance]
  ADD CONSTRAINT [FK_Maintenance_Users_ModifiedBy] FOREIGN KEY ([ModifiedBy]) REFERENCES [dbo].[Users] ([UserID])
GO