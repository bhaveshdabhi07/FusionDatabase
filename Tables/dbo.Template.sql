CREATE TABLE [dbo].[Template] (
  [ID] [int] IDENTITY,
  [UserModuleID] [int] NOT NULL,
  [EntityID] [int] NOT NULL,
  [TemplateRecordID] [bigint] NOT NULL,
  [TypeID] [int] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[Template]
  ADD CONSTRAINT [FK_Template_Entity] FOREIGN KEY ([EntityID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[Template]
  ADD CONSTRAINT [FK_Template_UserModule] FOREIGN KEY ([UserModuleID]) REFERENCES [dbo].[UserModule] ([UserModuleId])
GO