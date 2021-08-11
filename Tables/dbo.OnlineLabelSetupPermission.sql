CREATE TABLE [dbo].[OnlineLabelSetupPermission] (
  [LabelPermissionId] [int] IDENTITY,
  [LabelID] [int] NULL,
  [UserLevelID] [int] NULL,
  [LableDescription] [varchar](100) NULL,
  [IsVisible] [bit] NULL,
  [IsDisable] [bit] NULL,
  [IsRequired] [bit] NULL,
  [Color] [varchar](50) NULL,
  CONSTRAINT [PK_OnlineLabelSetupPermission] PRIMARY KEY CLUSTERED ([LabelPermissionId])
)
ON [PRIMARY]
GO