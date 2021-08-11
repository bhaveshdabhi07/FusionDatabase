CREATE TABLE [dbo].[UserSubModuleSetting] (
  [UserSubModuleSettingID] [int] IDENTITY,
  [UserID] [int] NULL,
  [UserModulePermissionID] [int] NULL,
  [Position] [int] NULL,
  CONSTRAINT [PK_UserSubModuleSetting] PRIMARY KEY CLUSTERED ([UserSubModuleSettingID])
)
ON [PRIMARY]
GO