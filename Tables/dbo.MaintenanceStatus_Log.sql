CREATE TABLE [dbo].[MaintenanceStatus_Log] (
  [LogID] [int] IDENTITY,
  [MaintenanceID] [int] NULL,
  [OldStatusID] [int] NULL,
  [StatusID] [int] NULL,
  [Date] [datetime] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_MaintenanceStatus_Log] PRIMARY KEY CLUSTERED ([LogID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[MaintenanceStatus_Log]
  ADD CONSTRAINT [FK_MaintenanceStatus_Log_Lookup_OldStatus] FOREIGN KEY ([OldStatusID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[MaintenanceStatus_Log]
  ADD CONSTRAINT [FK_MaintenanceStatus_Log_Lookup_Status] FOREIGN KEY ([StatusID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[MaintenanceStatus_Log]
  ADD CONSTRAINT [FK_MaintenanceStatus_Log_Maintenance] FOREIGN KEY ([MaintenanceID]) REFERENCES [dbo].[Maintenance] ([MaintenanceID])
GO

ALTER TABLE [dbo].[MaintenanceStatus_Log]
  ADD CONSTRAINT [FK_MaintenanceStatus_Log_Users] FOREIGN KEY ([UserID]) REFERENCES [dbo].[Users] ([UserID])
GO