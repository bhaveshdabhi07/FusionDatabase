CREATE TABLE [dbo].[UserDashboardPermissions] (
  [UserDashboardPermissionId] [int] IDENTITY,
  [UserDashboardId] [int] NULL,
  [UserLevelId] [int] NULL,
  PRIMARY KEY CLUSTERED ([UserDashboardPermissionId])
)
ON [PRIMARY]
GO