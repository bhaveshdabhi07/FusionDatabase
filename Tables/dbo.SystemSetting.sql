CREATE TABLE [dbo].[SystemSetting] (
  [Id] [int] IDENTITY,
  [SettingName] [nvarchar](100) NOT NULL,
  [SettingValue] [nvarchar](max) NULL,
  [SettingType] [nvarchar](4000) NULL,
  [SettingModule] [nvarchar](4000) NULL,
  [SettingControlName] [nvarchar](4000) NULL,
  [OrderNumber] [nvarchar](4000) NULL,
  [ToolTipDesc] [nvarchar](4000) NULL,
  [Section] [nvarchar](100) NULL,
  PRIMARY KEY CLUSTERED ([Id])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO