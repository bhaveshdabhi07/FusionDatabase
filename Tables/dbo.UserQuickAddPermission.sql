CREATE TABLE [dbo].[UserQuickAddPermission] (
  [UserQuickAddPermissionID] [int] IDENTITY,
  [UserLevelID] [int] NULL,
  [UserModulePermissionID] [int] NULL,
  PRIMARY KEY CLUSTERED ([UserQuickAddPermissionID])
)
ON [PRIMARY]
GO