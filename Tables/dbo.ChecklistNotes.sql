CREATE TABLE [dbo].[ChecklistNotes] (
  [ID] [int] IDENTITY,
  [ChecklistTemplateID] [int] NULL,
  [ChecklistResult] [varchar](10) NULL,
  [NoteTypeID] [int] NULL,
  [NoteSubTypeID] [int] NULL,
  [Subject] [varchar](500) NULL,
  [IsPopupNote] [bit] NULL,
  [Description] [varchar](8000) NULL,
  CONSTRAINT [PK_ChecklistNotes] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[ChecklistNotes]
  ADD CONSTRAINT [FK_ChecklistNotes_JobCheckListTemplate] FOREIGN KEY ([ChecklistTemplateID]) REFERENCES [dbo].[JobCheckListTemplate] ([JobCheckListTemplateId])
GO