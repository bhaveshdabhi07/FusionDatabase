CREATE TABLE [dbo].[SystemWidgetFilterPermission] (
  [WidgetFilterPemissionID] [int] IDENTITY,
  [FilterID] [int] NULL,
  [UserID] [int] NULL,
  [RoleID] [int] NULL,
  [Position] [int] NULL,
  [IsHidden] [bit] NULL,
  [isOptionFilterEnable] [bit] NULL,
  [IsLeftBlockEnable] [bit] NULL,
  [NewWigetName] [nvarchar](max) NULL,
  CONSTRAINT [PK_SystemWidgetFilterPermission] PRIMARY KEY CLUSTERED ([WidgetFilterPemissionID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO