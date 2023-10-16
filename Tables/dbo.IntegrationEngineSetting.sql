CREATE TABLE [dbo].[IntegrationEngineSetting] (
  [ID] [int] IDENTITY,
  [IntegrationEngineInfoID] [int] NOT NULL CONSTRAINT [DF_IntegrationEngineSetting_IntegrationEngineInfoID] DEFAULT (-1),
  [FriendlySettingName] [varchar](50) NOT NULL CONSTRAINT [DF_IntegrationEngineSetting_FriendlySettingName] DEFAULT (''),
  [InternalSettingName] [varchar](50) NOT NULL CONSTRAINT [DF_IntegrationEngineSetting_SettingName] DEFAULT (''),
  [SettingValue] [varchar](1024) NULL CONSTRAINT [DF_IntegrationEngineSetting_SettingValue] DEFAULT (''),
  [IsEncrypted] [bit] NOT NULL CONSTRAINT [DF_IntegrationEngineSetting_IsEncrypted] DEFAULT (0),
  [EncryptionIV] [varchar](128) NOT NULL CONSTRAINT [DF_IntegrationEngineSetting_EcryptionIV] DEFAULT (''),
  [Description] [varchar](255) NOT NULL CONSTRAINT [DF_IntegrationEngineSetting_Description] DEFAULT ('')
)
ON [PRIMARY]
GO

CREATE INDEX [IX_EngSetting_ID_Name]
  ON [dbo].[IntegrationEngineSetting] ([IntegrationEngineInfoID], [InternalSettingName])
  INCLUDE ([SettingValue], [IsEncrypted], [EncryptionIV])
  ON [PRIMARY]
GO