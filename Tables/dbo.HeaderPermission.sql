CREATE TABLE [dbo].[HeaderPermission] (
  [HeaderPermissionID] [int] IDENTITY,
  [UserLevelID] [int] NULL,
  [HeaderID] [int] NULL,
  [DisplayName] [varchar](5000) NULL,
  [IsHidden] [bit] NULL,
  [Position] [int] NULL,
  CONSTRAINT [PK_HeaderPermission] PRIMARY KEY CLUSTERED ([HeaderPermissionID])
)
ON [PRIMARY]
GO