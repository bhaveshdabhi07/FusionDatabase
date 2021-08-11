CREATE TABLE [dbo].[AccDocumentImportTemplate] (
  [DocumentImportTemplateID] [int] IDENTITY,
  [TemplateName] [varchar](500) NULL,
  [RowsToSkip] [int] NULL,
  [DocType] [varchar](255) NULL,
  CONSTRAINT [PK_AccDocumentImportTemplate] PRIMARY KEY CLUSTERED ([DocumentImportTemplateID])
)
ON [PRIMARY]
GO