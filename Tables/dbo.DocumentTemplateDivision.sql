CREATE TABLE [dbo].[DocumentTemplateDivision] (
  [TemplateDivisionID] [int] IDENTITY,
  [TemplateID] [int] NULL,
  [DivisionID] [int] NULL,
  CONSTRAINT [PK_DocumentTemplateDivision] PRIMARY KEY CLUSTERED ([TemplateDivisionID])
)
ON [PRIMARY]
GO