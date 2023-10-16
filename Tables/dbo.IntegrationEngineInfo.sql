CREATE TABLE [dbo].[IntegrationEngineInfo] (
  [ID] [int] IDENTITY,
  [FriendlyName] [varchar](100) NOT NULL CONSTRAINT [DF_IntegrationEngineInfo_FriendlyName] DEFAULT (''),
  [InternalName] [varchar](100) NOT NULL CONSTRAINT [DF_IntegrationEngineInfo_InternalName] DEFAULT (''),
  [EncryptionKey] [varchar](32) NOT NULL CONSTRAINT [DF_IntegrationEngineInfo_EncryptionKey] DEFAULT ('FusionFusionFusionFusionFusionFu')
)
ON [PRIMARY]
GO