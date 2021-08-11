CREATE TABLE [dbo].[MobileApp_Settings_JobsApp] (
  [Id] [int] IDENTITY,
  [SettingType] [nvarchar](100) NULL,
  [SettingName] [nvarchar](100) NULL,
  [SettingValue] [nvarchar](max) NULL,
  [ByUserId] [int] NULL,
  [IsApplicableToAll] [bit] NULL,
  [IsForJobsApp] [bit] NOT NULL,
  CONSTRAINT [PK__MobileAp__3214EC07426F4FB7] PRIMARY KEY CLUSTERED ([Id])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO