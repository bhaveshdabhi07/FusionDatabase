CREATE TABLE [dbo].[IntegrationDataMap] (
  [ID] [int] IDENTITY,
  [IntegrationEngineInfoID] [int] NOT NULL CONSTRAINT [DF_IntegrationMapping_IntegrationID] DEFAULT (-1),
  [LocalTableName] [varchar](50) NOT NULL CONSTRAINT [DF_IntegrationMapping_LocalTableName] DEFAULT (''),
  [LocalRecordID] [varchar](50) NOT NULL CONSTRAINT [DF_IntegrationMapping_LocalRecordID] DEFAULT (''),
  [RemoteModuleName] [varchar](50) NOT NULL CONSTRAINT [DF_IntegrationMapping_RemoteModuleName] DEFAULT (''),
  [RemoteRecordID] [varchar](50) NOT NULL CONSTRAINT [DF_IntegrationMapping_RemoteRecordID] DEFAULT (''),
  [LastSyncToLocal] [datetime2] NOT NULL CONSTRAINT [DF_IntegrationMapping_LastSyncToLocal] DEFAULT ('1970-01-01'),
  [LastSyncToRemote] [datetime2] NOT NULL CONSTRAINT [DF_IntegrationMapping_LastSyncToRemote] DEFAULT ('1970-01-01')
)
ON [PRIMARY]
GO

CREATE INDEX [IX_DataMap_Local]
  ON [dbo].[IntegrationDataMap] ([IntegrationEngineInfoID], [LocalTableName], [LocalRecordID])
  INCLUDE ([RemoteModuleName], [RemoteRecordID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DataMap_Remote]
  ON [dbo].[IntegrationDataMap] ([IntegrationEngineInfoID], [RemoteModuleName], [RemoteRecordID])
  INCLUDE ([LocalTableName], [LocalRecordID])
  ON [PRIMARY]
GO