CREATE TABLE [dbo].[AccDocumentImportMapping] (
  [DocumentImportMapping] [int] IDENTITY,
  [DocumentImportTemplateID] [int] NULL,
  [FieldID] [int] NULL,
  [FromColumn] [int] NULL,
  [FromCell] [varchar](20) NULL,
  [ManualValue] [varchar](8000) NULL,
  CONSTRAINT [PK_AccDocumentImportMapping] PRIMARY KEY CLUSTERED ([DocumentImportMapping])
)
ON [PRIMARY]
GO