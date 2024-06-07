CREATE TABLE [dbo].[DocumentTemplateDocLink] (
  [ID] [int] IDENTITY,
  [DocumentTemplateID] [int] NULL,
  [DocType] [varchar](50) NULL,
  [DocID] [bigint] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO