CREATE TABLE [dbo].[OnboardDivisionStatusSettingMapping] (
  [ID] [int] IDENTITY,
  [SystemSettingID] [int] NULL,
  [DivisionID] [int] NULL,
  [Value] [nvarchar](max) NULL,
  CONSTRAINT [PK_OnboardDivisionStatusSettingMapping] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[OnboardDivisionStatusSettingMapping]
  ADD CONSTRAINT [FK_OnboardDivisionStatusSettingMapping_Lookup] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[OnboardDivisionStatusSettingMapping]
  ADD CONSTRAINT [FK_OnboardDivisionStatusSettingMapping_SystemSetting] FOREIGN KEY ([SystemSettingID]) REFERENCES [dbo].[SystemSetting] ([Id])
GO