CREATE TABLE [dbo].[QuickAddNewModulePermission] (
  [QuickAddNewModulePerId] [int] IDENTITY,
  [QuickAddNewModuleId] [int] NULL,
  [UserLevelId] [int] NULL,
  [DisplayName] [varchar](500) NULL,
  [IsHidden] [bit] NULL,
  [Position] [int] NULL,
  CONSTRAINT [PK_QuickAddNewModulePermission] PRIMARY KEY CLUSTERED ([QuickAddNewModulePerId])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[QuickAddNewModulePermission]
  ADD CONSTRAINT [FK_QuickAddNewModulePermission_QuickAddNewModule] FOREIGN KEY ([QuickAddNewModuleId]) REFERENCES [dbo].[QuickAddNewModule] ([QuickAddNewModuleId])
GO

ALTER TABLE [dbo].[QuickAddNewModulePermission]
  ADD CONSTRAINT [FK_QuickAddNewModulePermission_QuickAddNewModulePermission] FOREIGN KEY ([QuickAddNewModulePerId]) REFERENCES [dbo].[QuickAddNewModulePermission] ([QuickAddNewModulePerId])
GO