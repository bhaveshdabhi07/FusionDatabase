CREATE TABLE [dbo].[OnlineLabelSetupPermission] (
  [LabelPermissionId] [int] IDENTITY,
  [LabelID] [int] NULL,
  [UserLevelID] [int] NULL,
  [LableDescription] [nvarchar](max) NULL,
  [IsVisible] [bit] NULL,
  [IsDisable] [bit] NULL,
  [IsRequired] [bit] NULL,
  [Color] [varchar](50) NULL,
  [TypeID] [int] NULL,
  [HelpInfo] [varchar](max) NULL,
  [IsAuditTrail] [bit] NULL,
  [BGColor] [varchar](20) NULL,
  [IsDataChange] [bit] NOT NULL DEFAULT (0),
  [IsFireSP] [bit] NOT NULL DEFAULT (0),
  CONSTRAINT [PK_OnlineLabelSetupPermission] PRIMARY KEY CLUSTERED ([LabelPermissionId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_OnlineLabelSetupPermission_Lab_UL]
  ON [dbo].[OnlineLabelSetupPermission] ([LabelID], [UserLevelID])
  INCLUDE ([LableDescription], [IsVisible], [IsDisable], [IsRequired], [Color], [TypeID])
  ON [PRIMARY]
GO