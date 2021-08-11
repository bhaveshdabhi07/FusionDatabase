CREATE TABLE [dbo].[PrintOutSpecial] (
  [PrintOutSpecialID] [int] IDENTITY,
  [UseDifferentTemplates] [bit] NULL,
  [DocumentType] [varchar](500) NULL,
  [IncludeColour] [bit] NULL,
  [SpecialTemplateID] [int] NULL,
  [Iscomponent] [bit] NULL,
  [ForceWord] [bit] NULL
)
ON [PRIMARY]
GO