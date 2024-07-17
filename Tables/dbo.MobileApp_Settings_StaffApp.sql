CREATE TABLE [dbo].[MobileApp_Settings_StaffApp] (
  [id] [int] IDENTITY,
  [SettingType] [nvarchar](100) NULL,
  [SettingName] [nvarchar](100) NULL,
  [SettingValue] [nvarchar](max) NULL,
  [ByUserId] [int] NULL,
  [IsApplicableToAll] [bit] NULL,
  [ByUserLevelID] [int] NULL,
  CONSTRAINT [PK_MobileApp_Settings_StaffApp] PRIMARY KEY CLUSTERED ([id])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO