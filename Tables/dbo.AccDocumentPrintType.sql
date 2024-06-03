CREATE TABLE [dbo].[AccDocumentPrintType] (
  [ID] [int] IDENTITY,
  [DocID] [bigint] NOT NULL,
  [DocType] [varchar](50) NOT NULL,
  [TemplateID] [int] NOT NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO