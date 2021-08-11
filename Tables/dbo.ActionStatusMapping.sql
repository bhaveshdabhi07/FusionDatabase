CREATE TABLE [dbo].[ActionStatusMapping] (
  [StatusMappingID] [int] IDENTITY,
  [StatusID] [int] NULL,
  [ActionGroupID] [int] NULL,
  [UserID] [int] NULL,
  [isHidden] [bit] NULL,
  [Position] [int] NULL,
  [ClassType] [varchar](500) NULL,
  [RoleID] [int] NULL,
  [Color] [varchar](50) NULL,
  [isShowInBottomBar] [bit] NULL,
  [UseCustomColor] [bit] NULL,
  CONSTRAINT [PK_ActionStatusMapping] PRIMARY KEY CLUSTERED ([StatusMappingID])
)
ON [PRIMARY]
GO