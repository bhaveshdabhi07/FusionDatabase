CREATE TABLE [dbo].[StatusViewColumn] (
  [StatusViewColumnID] [int] IDENTITY,
  [UserID] [int] NULL,
  [StatusID] [int] NULL,
  [isHidden] [bit] NULL,
  [Position] [int] NULL,
  [ClassType] [nvarchar](50) NULL,
  [RoleID] [int] NULL,
  [isListStatus] [bit] NULL,
  [StatusColor] [varchar](50) NULL,
  [isShowInBottomBar] [bit] NULL,
  [isHidden2] [bit] NULL,
  [LinkTo] [int] NULL,
  [isDocUploadRequired] [bit] NULL,
  [UseCustomColor] [bit] NULL,
  [Label] [nvarchar](1000) NULL,
  [IsDisabled] [bit] NOT NULL CONSTRAINT [DF_StatusViewColumn_IsDisabled] DEFAULT (0),
  [IsHiddenInList] [bit] NOT NULL DEFAULT (0),
  [IsFollowStatusSequence] [bit] NOT NULL DEFAULT (0),
  [ShowPopupNotes] [bit] NOT NULL DEFAULT (0),
  [IsDefault] [bit] NOT NULL CONSTRAINT [DF_StatusViewColumn_IsDefault] DEFAULT (0),
  CONSTRAINT [PK_LeadStatusViewColumn] PRIMARY KEY CLUSTERED ([StatusViewColumnID])
)
ON [PRIMARY]
GO