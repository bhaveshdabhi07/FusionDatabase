CREATE TABLE [dbo].[SystemSettingLookupConfig] (
  [ID] [int] IDENTITY,
  [SystemSettingID] [int] NOT NULL,
  [LookupID] [int] NOT NULL,
  [SettingValue] [nvarchar](max) NULL,
  CONSTRAINT [PK_OnboardDivisionStatusSettingMapping] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[SystemSettingLookupConfig]
  ADD CONSTRAINT [FK_SystemSettingLookupConfig_Lookup] FOREIGN KEY ([LookupID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[SystemSettingLookupConfig]
  ADD CONSTRAINT [FK_SystemSettingLookupConfig_SystemSetting] FOREIGN KEY ([SystemSettingID]) REFERENCES [dbo].[SystemSetting] ([Id])
GO