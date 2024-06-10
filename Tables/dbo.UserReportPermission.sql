CREATE TABLE [dbo].[UserReportPermission] (
  [UserReportPermissionID] [int] IDENTITY,
  [UserReportID] [int] NULL,
  [UserLevelID] [int] NULL,
  [Position] [int] NULL,
  [Label] [nvarchar](100) NULL,
  [IsHidden] [bit] NOT NULL DEFAULT (0),
  CONSTRAINT [PK_UserReportPermission] PRIMARY KEY CLUSTERED ([UserReportPermissionID])
)
ON [PRIMARY]
GO