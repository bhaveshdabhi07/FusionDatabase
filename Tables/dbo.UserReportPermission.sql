CREATE TABLE [dbo].[UserReportPermission] (
  [UserReportPermissionID] [int] IDENTITY,
  [UserReportID] [int] NULL,
  [UserLevelID] [int] NULL,
  [Position] [int] NULL,
  CONSTRAINT [PK_UserReportPermission] PRIMARY KEY CLUSTERED ([UserReportPermissionID])
)
ON [PRIMARY]
GO