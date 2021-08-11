CREATE TABLE [dbo].[SystemWidgetPermission] (
  [WidgetPermissionID] [int] IDENTITY,
  [WidgetID] [int] NULL,
  [UserID] [int] NULL,
  [RoleID] [int] NULL,
  [Position] [int] NULL,
  [Section] [int] NULL,
  [FilterID] [int] NULL,
  CONSTRAINT [PK_SystemWidgetPermission] PRIMARY KEY CLUSTERED ([WidgetPermissionID])
)
ON [PRIMARY]
GO