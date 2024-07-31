CREATE TABLE [dbo].[MobileApp_Settings] (
  [Id] [int] IDENTITY,
  [SettingType] [nvarchar](100) NULL,
  [SettingName] [nvarchar](100) NULL,
  [SettingValue] [nvarchar](max) NULL,
  [ByUserId] [int] NULL,
  [IsApplicableToAll] [bit] NULL,
  [IsForJobsApp] [bit] NOT NULL,
  [ByUserLevelID] [int] NULL,
  [IsForStaffApp] [bit] NULL,
  CONSTRAINT [PK__MobileApp_Settin__390515B7] PRIMARY KEY CLUSTERED ([Id])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO