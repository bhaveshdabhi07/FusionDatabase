CREATE TABLE [dbo].[ChecklistUserlevelMapping] (
  [MappingID] [int] IDENTITY,
  [ChecklistTemplateID] [int] NOT NULL,
  [UserLevelID] [int] NOT NULL,
  PRIMARY KEY CLUSTERED ([MappingID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[ChecklistUserlevelMapping]
  ADD FOREIGN KEY ([ChecklistTemplateID]) REFERENCES [dbo].[JobCheckListTemplate] ([JobCheckListTemplateId])
GO

ALTER TABLE [dbo].[ChecklistUserlevelMapping]
  ADD FOREIGN KEY ([UserLevelID]) REFERENCES [dbo].[UserLevel] ([UserLevelID])
GO