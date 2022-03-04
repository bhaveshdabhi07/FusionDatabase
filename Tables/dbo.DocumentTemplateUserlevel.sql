CREATE TABLE [dbo].[DocumentTemplateUserlevel] (
  [DocumentTemplateUserlevelID] [int] IDENTITY,
  [TemplateID] [int] NULL,
  [UserlevelID] [int] NULL,
  CONSTRAINT [PK_DocumentTemplateUserlevel] PRIMARY KEY CLUSTERED ([DocumentTemplateUserlevelID])
)
ON [PRIMARY]
GO