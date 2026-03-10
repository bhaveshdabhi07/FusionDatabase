CREATE TABLE [dbo].[UserModulePermission] (
  [UserModulePermissionId] [int] IDENTITY,
  [UserModuleId] [int] NOT NULL,
  [PermissionName] [nvarchar](100) NULL,
  [ModuleURL] [nvarchar](255) NULL,
  [Position] [nvarchar](50) NULL,
  [Description] [nvarchar](max) NULL,
  [Label] [nvarchar](4000) NULL,
  [QuickAddDisplay] [bit] NULL,
  [UserSubModuleID] [int] NULL,
  [IconPath] [varchar](max) NULL,
  [DisplayLabel] [varchar](5000) NULL,
  [IsCRMApp] [bit] NULL,
  [IsStaffApp] [bit] NOT NULL DEFAULT (0),
  [IconColor] [varchar](7) NOT NULL DEFAULT ('#BEBEBE'),
  [ModuleBackgroundColor] [varchar](7) NOT NULL DEFAULT ('#305496'),
  [IsIFrame] [bit] NOT NULL DEFAULT (0),
  [IsOpenInNewTab] [bit] NOT NULL DEFAULT (0),
  PRIMARY KEY CLUSTERED ([UserModulePermissionId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO