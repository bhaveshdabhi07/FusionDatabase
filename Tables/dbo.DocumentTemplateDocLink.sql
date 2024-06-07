CREATE TABLE [dbo].[DocumentTemplateDocLink] (
  [ID] [int] IDENTITY,
  [DocumentTemplateID] [int] NOT NULL,
  [DocType] [varchar](50) NOT NULL,
  [DocID] [bigint] NOT NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO