CREATE TABLE [dbo].[UserTabPermission] (
  [UserTabPermissionID] [int] IDENTITY,
  [UserViewTabID] [int] NULL,
  [UserID] [int] NULL,
  [RoleID] [int] NULL,
  [IsHidden] [bit] NULL,
  [Position] [int] NULL,
  [NewTabName] [varchar](5000) NULL,
  [TypeID] [int] NULL,
  CONSTRAINT [PK_UserTabPermission] PRIMARY KEY CLUSTERED ([UserTabPermissionID])
)
ON [PRIMARY]
GO