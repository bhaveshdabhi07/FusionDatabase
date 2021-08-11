CREATE TABLE [dbo].[UserLevelPermission] (
  [UserLevelPermissionId] [int] IDENTITY,
  [UserModulePermissionId] [int] NOT NULL,
  [UserLevelId] [int] NOT NULL,
  PRIMARY KEY CLUSTERED ([UserLevelPermissionId])
)
ON [PRIMARY]
GO