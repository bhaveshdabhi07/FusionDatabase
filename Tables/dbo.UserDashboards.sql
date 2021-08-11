CREATE TABLE [dbo].[UserDashboards] (
  [UserDashboardId] [int] IDENTITY,
  [Name] [nvarchar](4000) NULL,
  [URL] [nvarchar](4000) NULL,
  [Label] [nvarchar](4000) NULL,
  PRIMARY KEY CLUSTERED ([UserDashboardId])
)
ON [PRIMARY]
GO