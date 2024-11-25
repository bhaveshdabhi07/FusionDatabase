CREATE TABLE [dbo].[RecordTemplate] (
  [ID] [int] IDENTITY,
  [UserModuleID] [int] NOT NULL,
  [TemplateRecordID] [bigint] NOT NULL,
  [EntityID] [int] NULL,
  [TypeID] [int] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[RecordTemplate]
  ADD CONSTRAINT [FK_Template_UserModule] FOREIGN KEY ([UserModuleID]) REFERENCES [dbo].[UserModule] ([UserModuleId])
GO