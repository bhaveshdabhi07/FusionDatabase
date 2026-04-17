CREATE TABLE [dbo].[OnlineLabelSetupMapping] (
  [ID] [int] IDENTITY,
  [LabelPermissionId] [int] NULL,
  [SPName] [varchar](100) NULL,
  [ParamName] [varchar](50) NULL,
  CONSTRAINT [PK_OnlineLabelSetupMapping] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[OnlineLabelSetupMapping]
  ADD CONSTRAINT [FK_OnlineLabelSetupMapping_OnlineLabelSetupPermission] FOREIGN KEY ([LabelPermissionId]) REFERENCES [dbo].[OnlineLabelSetupPermission] ([LabelPermissionId])
GO